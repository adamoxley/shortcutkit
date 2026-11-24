import Foundation
import ShortcutKit

extension Epic.Full {
    /// An epic as ``Sample/epic`` describes it, for code that takes SDK models and has no transport.
    public static var sample: Epic.Full { decoded(.epic) }

    /// The epics of ``Sample/epicsFirstPage``.
    public static var samples: [Epic.Full] { decodedPage(.epicsFirstPage) }
}

private struct Entity<Value: Decodable>: Decodable { let entity: Value }
private struct Entities<Value: Decodable>: Decodable { let entities: [Value] }

private func decoded<Value: Decodable>(_ sample: Sample) -> Value {
    do {
        return try ResponseDecoder.make().decode(Entity<Value>.self, from: sample.data).entity
    } catch {
        preconditionFailure("The bundled sample \(sample.name) no longer decodes: \(error)")
    }
}

private func decodedPage<Value: Decodable>(_ sample: Sample) -> [Value] {
    do {
        return try ResponseDecoder.make().decode(Entities<Value>.self, from: sample.data).entities
    } catch {
        preconditionFailure("The bundled sample \(sample.name) no longer decodes: \(error)")
    }
}
