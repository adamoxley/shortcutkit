import Foundation

extension KeyResult {
    /// The fields of a key result that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value. `measure` is not one API field
    /// but four read together: `type` and the three values. Asking for it asks for all four, and it builds one
    /// ``Measure`` from them, so a model that declares `measure` needs no more.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, KeyResult.ID>("id")
        public static let name = FieldDescriptor<Field, String>("name")
        public static let type = FieldDescriptor<Field, Kind>("type")
        public static let progress = FieldDescriptor<Field, Int>("progress")
        public static let objective = FieldDescriptor<Field, Objective.Slim>("objective")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let uri = FieldDescriptor<Field, URL>("uri")

        static let initialObservedValue = FieldDescriptor<Field, KeyResultValue>("initial_observed_value")
        static let currentObservedValue = FieldDescriptor<Field, KeyResultValue>("current_observed_value")
        static let currentTargetValue = FieldDescriptor<Field, KeyResultValue>("current_target_value")

        /// `type` and the three values, read as one ``KeyResult/Measure``.
        public static let measure = CompositeDescriptor<Field, Measure>(
            type, initialObservedValue, currentObservedValue, currentTargetValue
        ) { type, initial, current, target in
            try Measure(type: type, initial: initial, current: current, target: target)
        }
    }
}
