//
//  SummaryController.swift
//  ZakFitAPI
//
//  Created by Aesmond on 02/12/2026.
//

import Fluent
import SQLKit
import Vapor

/// Résumés du jour, de la semaine et de l'historique
struct SummaryController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let summary = routes.grouped("summary")
        summary.get("day", use: day)
        summary.get("week", use: week)
        summary.get("history", use: history)
    }

    /// GET /summary/day?date=2026-11-23
    @Sendable
    func day(req: Request) async throws -> DaySummaryDTO {
        let user = try await req.auth.require(UserPayload.self).findUser(on: req.db)
        let userID = try user.requireID()
        let day = req.query[String.self, at: "date"] ?? ParisCalendar.today()
        let range = try ParisCalendar.dayRange(for: day)
        let weekDays = try ParisCalendar.days(endingOn: day, count: 7)
        let weekStart = try ParisCalendar.dayRange(for: weekDays.first ?? day).start
        let weekRange = (start: weekStart, end: range.end)
        let sql = try sqlDatabase(req)

        let nutrition = try await nutritionTotals(userID: userID, range: range, on: sql)
        let activity = try await activityTotals(userID: userID, range: range, on: sql)
        let weekActivity = try await activityTotals(userID: userID, range: weekRange, on: sql)
        let goal = try await findGoal(userID: userID, on: req.db)

        let consumed = nutrition.totals.rounded()
        var target: NutritionDTO?
        var remainingKcal: Int?
        if let goal {
            target = NutritionDTO(kcal: Double(goal.dailyCalories), protein: Double(goal.proteinG),
                                  carbs: Double(goal.carbsG), fat: Double(goal.fatG))
            remainingKcal = goal.dailyCalories - Int(consumed.kcal)
        }
        let messages = MessageBuilder.messages(
            consumedKcal: Int(consumed.kcal),
            mealCount: nutrition.mealCount,
            todayActivity: activity,
            weekActivity: weekActivity,
            target: weeklyTarget(goal)
        )

        return DaySummaryDTO(
            date: day,
            mealCount: nutrition.mealCount,
            consumed: consumed,
            target: target,
            remainingKcal: remainingKcal,
            activity: activity,
            weekActivity: weekActivity,
            messages: messages
        )
    }

    /// GET /summary/week?date=2026-11-23 : les 7 jours qui finissent à cette date
    @Sendable
    func week(req: Request) async throws -> WeekSummaryDTO {
        let user = try await req.auth.require(UserPayload.self).findUser(on: req.db)
        let userID = try user.requireID()
        let lastDay = req.query[String.self, at: "date"] ?? ParisCalendar.today()
        let dayList = try ParisCalendar.days(endingOn: lastDay, count: 7)

        let days = try await dayTotals(dayList, userID: userID, on: sqlDatabase(req))
        let goal = try await findGoal(userID: userID, on: req.db)

        return WeekSummaryDTO(
            from: dayList.first ?? lastDay,
            to: lastDay,
            days: days,
            activity: days.reduce(ActivityTotalsDTO.zero) { $0 + $1.activity },
            target: weeklyTarget(goal)
        )
    }

    /// GET /summary/history?from=2026-11-01&to=2026-11-30 
    @Sendable
    func history(req: Request) async throws -> HistoryDTO {
        let user = try await req.auth.require(UserPayload.self).findUser(on: req.db)
        let userID = try user.requireID()
        guard let from = req.query[String.self, at: "from"],
              let to = req.query[String.self, at: "to"]
        else {
            throw Abort(.badRequest, reason: "from and to are required (YYYY-MM-DD)")
        }
        let dayList = try ParisCalendar.days(from: from, to: to)

        let days = try await dayTotals(dayList, userID: userID, on: sqlDatabase(req))

        return HistoryDTO(
            from: from,
            to: to,
            days: days,
            mealCount: days.reduce(0) { $0 + $1.mealCount },
            kcalConsumed: days.reduce(0) { $0 + $1.kcalConsumed },
            activity: days.reduce(ActivityTotalsDTO.zero) { $0 + $1.activity }
        )
    }

    /// Un total par jour
    private func dayTotals(_ dayList: [String], userID: UUID, on sql: any SQLDatabase) async throws -> [DayTotalsDTO] {
        var days: [DayTotalsDTO] = []
        for day in dayList {
            let range = try ParisCalendar.dayRange(for: day)
            let nutrition = try await nutritionTotals(userID: userID, range: range, on: sql)
            let activity = try await activityTotals(userID: userID, range: range, on: sql)
            days.append(DayTotalsDTO(date: day,
                                     mealCount: nutrition.mealCount,
                                     kcalConsumed: Int(nutrition.totals.kcal.rounded()),
                                     activity: activity))
        }
        return days
    }

    private func findGoal(userID: UUID, on db: any Database) async throws -> Goal? {
        try await Goal.query(on: db)
            .filter(\.$user.$id == userID)
            .first()
    }

    private func weeklyTarget(_ goal: Goal?) -> WeeklyTargetDTO? {
        guard let goal else {
            return nil
        }
        return WeeklyTargetDTO(dailyCalories: goal.dailyCalories, sessions: goal.weeklySessions,
                               caloriesBurned: goal.weeklyCaloriesBurned, activeMinutes: goal.weeklyActiveMinutes)
    }

    // MARK: - Requêtes SQL en dur
    private func sqlDatabase(_ req: Request) throws -> any SQLDatabase {
        guard let sql = req.db as? any SQLDatabase else {
            throw Abort(.internalServerError, reason: "SQL database required")
        }
        return sql
    }

    /// Nombre de repas et totaux nutritionnels d'une période.
    private func nutritionTotals(userID: UUID, range: (start: Date, end: Date),
                                 on sql: any SQLDatabase) async throws -> (mealCount: Int, totals: NutritionDTO) {
        let row = try await sql.raw("""
            SELECT
                COUNT(DISTINCT x.meal_id) AS mealCount,
                COALESCE(SUM(x.kcal_per_100g * x.grams), 0) / 100 AS kcal,
                COALESCE(SUM(x.protein_per_100g * x.grams), 0) / 100 AS protein,
                COALESCE(SUM(x.carbs_per_100g * x.grams), 0) / 100 AS carbs,
                COALESCE(SUM(x.fat_per_100g * x.grams), 0) / 100 AS fat
            FROM (
                SELECT m.id AS meal_id,
                       f.kcal_per_100g, f.protein_per_100g, f.carbs_per_100g, f.fat_per_100g,
                       CASE mf.quantity_unit
                           WHEN 'unit' THEN mf.quantity * f.portion_weight_g
                           ELSE mf.quantity
                       END AS grams
                FROM meals AS m
                JOIN meal_foods AS mf ON mf.meal_id = m.id
                JOIN foods AS f ON f.id = mf.food_id
                WHERE m.user_id = \(bind: userID)
                  AND m.eaten_at >= \(bind: range.start)
                  AND m.eaten_at < \(bind: range.end)
            ) AS x
            """).first(decoding: NutritionRow.self)

        guard let row else {
            return (0, .zero)
        }
        return (row.mealCount, NutritionDTO(kcal: row.kcal, protein: row.protein, carbs: row.carbs, fat: row.fat))
    }

    /// Séances, minutes et kcal brûlées d'une période
    private func activityTotals(userID: UUID, range: (start: Date, end: Date),
                                on sql: any SQLDatabase) async throws -> ActivityTotalsDTO {
        let totals = try await sql.raw("""
            SELECT
                COUNT(*) AS sessions,
                CAST(COALESCE(SUM(duration_min), 0) AS SIGNED) AS activeMinutes,
                CAST(COALESCE(SUM(calories_burned), 0) AS SIGNED) AS caloriesBurned
            FROM activities
            WHERE user_id = \(bind: userID)
              AND performed_at >= \(bind: range.start)
              AND performed_at < \(bind: range.end)
            """).first(decoding: ActivityTotalsDTO.self)

        return totals ?? .zero
    }
}

private struct NutritionRow: Decodable {
    let mealCount: Int
    let kcal: Double
    let protein: Double
    let carbs: Double
    let fat: Double
}
