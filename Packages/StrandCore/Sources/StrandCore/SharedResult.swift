import Foundation

/// One result for every reader that asks with the same inputs.
///
/// Several surfaces compute the same expensive figure at the same moment: one dashboard change sets off
/// Today, its cards, the home screen widget and the watch, and each used to read and score the same raw
/// rows again. A reader passes a key that describes everything the result depends on. A finished result
/// for an equal key is returned as it is, and a reader that arrives while that key is being computed waits
/// for the same run instead of starting a second one. A different key computes afresh and replaces the
/// stored result. A nil key means the inputs cannot be described, so nothing is shared.
///
/// Only one result is kept: the readers ask for the figure of the moment, not for history.
@MainActor
public final class SharedResult<Key: Equatable, Value: Sendable> {
    private var stored: (key: Key, value: Value, generation: UInt64)?
    private var running: (key: Key, task: Task<Value, Never>, generation: UInt64)?
    private var generation: UInt64 = 0

    public init() {}

    /// The result for `key`, computed by `compute` only when no stored or running result has that key.
    /// The run is not tied to the reader that started it: other readers may be waiting for it, so a reader
    /// that is cancelled should check for cancellation itself once this returns.
    public func value(for key: Key?, compute: @escaping @MainActor @Sendable () async -> Value) async -> Value {
        guard let key else { return await compute() }
        if let stored, stored.key == key { return stored.value }
        if let running, running.key == key { return await running.task.value }
        generation &+= 1
        let mine = generation
        let task = Task { @MainActor in await compute() }
        running = (key, task, mine)
        let value = await task.value
        if running?.generation == mine { running = nil }
        // A run for a newer key may have finished first; an older result never replaces it.
        if (stored?.generation ?? 0) < mine { stored = (key, value, mine) }
        return value
    }

    /// Forgets the stored result, so the next reader computes again.
    public func reset() {
        stored = nil
    }
}
