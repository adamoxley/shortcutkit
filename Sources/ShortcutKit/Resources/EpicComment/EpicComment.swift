/// A comment on an epic, which the API calls an `EpicComment`. Its models and operations nest here.
///
/// Its identifier is a ``Comment/ID``, the same as the comments an epic embeds. A reply carries its parent in
/// `parentComment`. The API allows one level of replies and answers `422` to a reply to a reply.
public enum EpicComment {}
