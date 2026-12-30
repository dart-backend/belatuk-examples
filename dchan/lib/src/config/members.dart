import 'package:dchan/models.dart';
import 'package:jael3/jael3.dart';

/// Reads the members of the models for the templates.
///
/// Without a reflector, Jael only knows what the `toJson()` of a value holds:
/// its keys are in snake case, as `in_reply_to`, and it has no computed
/// getters, as `size`. A member that a template reads must be listed here.
Object? readModelMember(Object? target, String name) =>
    switch ((target, name)) {
      (Post post, 'userHash') => post.userHash,
      (Post post, 'createdAt') => post.createdAt,
      (Post post, 'inReplyTo') => post.inReplyTo,
      (Post post, 'attachments') => post.attachments,
      (Attachment attachment, 'sizeInBytes') => attachment.sizeInBytes,
      (Attachment attachment, 'size') => attachment.size,
      // `image`, `audio` or `video`, or `application` of any other file.
      (Attachment attachment, 'mediaType') => attachment.contentType.type,
      _ => noMember,
    };
