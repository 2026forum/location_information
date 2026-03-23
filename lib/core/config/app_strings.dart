/// Centralized configuration for all user-facing text.
/// Change values here to update labels, buttons, messages, and errors app-wide.
class AppStrings {
  AppStrings._();

  // ─── App Identity ─────────────────────────────────────────────────────────
  static const String appTitle = 'Feed';

  // ─── Content Types (nouns shown to users) ──────────────────────────────────
  static const String contentItemLabel = 'Post'; // e.g. "Post" or "Article"
  static const String contentItemLabelPlural = 'Posts';
  static const String commentLabel = 'Comment';
  static const String commentLabelPlural = 'Comments';

  // ─── Form Fields ──────────────────────────────────────────────────────────
  static const String fieldTitle = 'Title';
  static const String fieldContent = 'Content';
  static const String fieldLink = 'Link';
  static const String fieldEmail = 'Email';
  static const String fieldUsername = 'Username (optional)';
  static const String fieldComment = 'Comment';

  // ─── Buttons ──────────────────────────────────────────────────────────────
  static const String buttonSignIn = 'Sign in';
  static const String buttonSignOut = 'Sign out';
  static const String buttonCreate = 'Create';
  static const String buttonSubmit = 'Submit';
  static const String buttonSave = 'Save';
  static const String buttonCancel = 'Cancel';
  static const String buttonSendLink = 'Send sign-in link';
  static const String buttonSignInAnonymously = 'Log in anonymously';
  static const String buttonAdd = 'Add';
  static const String buttonDelete = 'Delete';
  static const String buttonEdit = 'Edit';

  // ─── Navigation / Headers ──────────────────────────────────────────────────
  static const String navFeed = 'Feed';
  static const String navNewPost = 'New Post';
  static const String navSignIn = 'Sign in';
  static const String navSettings = 'Settings';

  // ─── Settings ─────────────────────────────────────────────────────────────
  static const String settingsThemeColor = 'App color';
  static const String settingsLightDark = 'Light / Dark theme';
  static const String settingsDisplayName = 'Display name';
  static const String settingsPasswordlessLink = 'Passwordless sign-in link';
  static const String settingsPasswordlessHint =
      'Enter your email to receive a sign-in link.';
  static const String settingsSaved = 'Settings saved.';

  // ─── Auth ─────────────────────────────────────────────────────────────────
  static const String authSignInPrompt = 'Enter your email to receive a sign-in link.';
  static const String authUsernameHint = 'Optional display name for posts and comments.';
  static const String authLinkSent = 'Check your email for the sign-in link.';
  static const String authLinkSentHint = 'Open the link on this device to continue.';
  static const String authSigningIn = 'Signing in...';
  static const String authErrorGeneric = 'Something went wrong. Please try again.';
  static const String authErrorInvalidEmail = 'Please enter a valid email address.';
  static const String anonymous = 'anonymous';

  // ─── Post / Content ───────────────────────────────────────────────────────
  static const String postCreated = 'Post created.';
  static const String postDeleted = 'Post deleted.';
  static const String postDeleteConfirmTitle = 'Delete post?';
  static const String postDeleteConfirmMessage =
      'This will permanently delete the post and all comments.';
  static const String postCreatePrompt = 'Add at least one of: title, content, or link.';
  static const String postValidationOneRequired = 'Please provide a title, content, or link.';
  static const String postValidationLinkInvalid = 'Please enter a valid, safe URL.';
  static const String postValidationLinkUnsafe = 'This link appears unsafe and cannot be used.';
  static const String postValidationTitleTooLong = 'Title must be 29 characters or less.';
  static const String postScoreLimitLabel = 'Remove when score reaches';

  // ─── Comments ─────────────────────────────────────────────────────────────
  static const String commentAdd = 'Add a comment';
  static const String commentOnePerUser = 'One comment per post.';
  static const String commentAdded = 'Comment added.';
  static const String commentDeleted = 'Comment deleted.';
  static const String commentErrorAlreadyExists = 'You have already commented on this post.';

  // ─── Voting ───────────────────────────────────────────────────────────────
  static const String voteUp = 'Upvote';
  static const String voteDown = 'Downvote';

  // ─── Empty States ─────────────────────────────────────────────────────────
  static const String emptyFeed = 'No posts yet. Be the first to create one.';
  static const String emptyComments = 'No comments yet.';

  // ─── Errors ───────────────────────────────────────────────────────────────
  static const String errorGeneric = 'Something went wrong. Please try again.';
  static const String errorNetwork = 'Network error. Check your connection.';
}
