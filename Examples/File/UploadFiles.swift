import Foundation
import ShortcutKit

// A file on disk is sent from disk. It is copied into a temporary file together with the rest of the request, a
// megabyte at a time, so a large upload is not held in memory. The temporary file is removed when the upload ends,
// whether it succeeds, fails or is cancelled.

/// Uploads a file and attaches it to a story, printing how far it has got.
///
/// The events say what is happening. `.progress` comes often as bytes go, and `.finished` comes once, last, with the
/// files the API created. A failure is thrown from the loop.
func uploadVideo(at url: URL, to story: Story.ID, with client: ShortcutClient) async throws {
    let upload = File.Upload(files: [.init(contentsOf: url)], storyID: story)

    do {
        for try await event in client.files.upload(upload) {
            switch event {
            case .progress(let progress):
                let percent = Int(progress.fractionCompleted * 100)

                print("\(percent)%  \(progress.bytesSent) of \(progress.bytesExpected) bytes")
            case .finished(let files):
                print("Uploaded \(files.map(\.name).joined(separator: ", "))")
            }
        }
    } catch ShortcutError.validation(let fields?, _) {
        // The upload was refused: before it was sent, for a file the API can't take, or by the API, for a story that
        // doesn't exist.
        print("Not uploaded: \(fields.map(\.name))")
    } catch ShortcutError.validation {
        print("Not uploaded: the API refused the request.")
    } catch ShortcutError.transport(let summary) {
        // The connection failed, perhaps part-way. The files may or may not have been created.
        print("Upload failed: \(summary)")
    }
}

/// Uploads several files and waits for the result, with a closure that is told the progress.
///
/// The name comes from the file on disk, and the content type from its extension, unless you give them.
func uploadPhotos(_ photos: [URL], with client: ShortcutClient) async throws -> [File.Full] {
    try await client.files.upload(.init(files: photos.map { .init(contentsOf: $0) })) { progress in
        print("\(Int(progress.fractionCompleted * 100))%")
    }
}

/// Uploads bytes that are already in memory. A name and a content type are needed, because there is no file to take
/// them from.
func uploadNotes(_ text: String, with client: ShortcutClient) async throws -> File.Full? {
    let file = File.Upload.Item(name: "notes.txt", contentType: "text/plain", data: Data(text.utf8))

    return try await client.files.upload(.init(files: [file]), onProgress: { _ in }).first
}

/// Stops an upload that is running. Cancelling the task cancels the upload, and nothing is created.
func startUploadingThenCancel(_ url: URL, with client: ShortcutClient) async {
    let task = Task {
        for try await _ in client.files.upload(.init(files: [.init(contentsOf: url)])) {}
    }

    task.cancel()
}
