import Foundation

/// A record that knows when it was last changed, so two copies can be merged record by record.
public protocol Stamped: Identifiable where ID == UUID {
    var updatedAt: Date? { get }
}

/// The records after a merge and how many were added or replaced.
public struct MergeResult<Item: Stamped> {
    public var items: [Item]
    public var added: Int
    public var updated: Int
}

/// Merges imported records into local ones: new records are added, a record changed later than the local copy
/// replaces it, nothing is ever deleted. Records without a date count as older than any dated one.
public func mergeNewer<Item: Stamped>(_ local: [Item], _ incoming: [Item]) -> MergeResult<Item> {
    var items = local
    var added = 0
    var updated = 0
    for record in incoming {
        if let index = items.firstIndex(where: { $0.id == record.id }) {
            if (record.updatedAt ?? .distantPast) > (items[index].updatedAt ?? .distantPast) {
                items[index] = record
                updated += 1
            }
        } else {
            items.append(record)
            added += 1
        }
    }
    return MergeResult(items: items, added: added, updated: updated)
}
