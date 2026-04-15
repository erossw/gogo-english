import Foundation
import SwiftData

@Model
final class OwnedItemModel {
    @Attribute(.unique) var itemID: String
    var purchasedAt: Date

    init(itemID: String, purchasedAt: Date) {
        self.itemID = itemID
        self.purchasedAt = purchasedAt
    }
}
