import JWT
import Vapor

func routes(_ app: Application) throws {

    // Routes publiques
    try app.register(collection: AuthController())

    // Routes protégées
    let protected = app.grouped(
        UserPayload.authenticator(),
        UserPayload.guardMiddleware(throwing: Abort(.unauthorized, reason: "Authentication required"))
    )
    try protected.register(collection: UserController())
    try protected.register(collection: FoodController())
    try protected.register(collection: MealController())
    try protected.register(collection: ActivityTypeController())
    try protected.register(collection: ActivityController())
    try protected.register(collection: GoalController())
    try protected.register(collection: SummaryController())
}
