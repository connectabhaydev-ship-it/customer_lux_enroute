import 'package:flutter/widgets.dart';

/// Component sizes, icon sizes and border widths.
/// Defaults follow Material 3 and platform accessibility guidelines.
@immutable
abstract final class AppSizes {
  const AppSizes._();

  /// Keyboard height from which a form gets the whole [AppSpacing.keyboardGap].
  static const double keyboardGapFullAt = 200;

  // ── Touch targets ──

  /// Minimum tappable size (M3 / Android accessibility: 48 dp; iOS HIG: 44 pt).
  static const double minTouchTarget = 48;

  // ── Icons ──
  /// Glyph inside a small badge (design: rating star, 12).
  static const double iconXxs = 12;
  static const double iconXs = 16;

  /// Chevron glyph height inside an [iconXs] frame ("View trip details ›").
  static const double chevronGlyph = 10;
  static const double iconSm = 20;
  static const double iconMd = 24;
  static const double iconLg = 32;
  static const double iconXl = 48;

  // ── Avatars ──
  static const double avatarSm = 32;
  static const double avatarMd = 40;
  static const double avatarLg = 56;
  static const double avatarXl = 96;

  /// A star on the rating bar (Rate Driver).
  static const double ratingStar = 36;

  /// Edit-photo badge on an avatar.
  static const double avatarBadge = 28;

  /// Unread count on a round icon button (min height and width).
  static const double countBadge = iconXs;

  /// Profile header photo (design: 124, white ring of [borderThick]).
  static const double avatarProfile = 124;

  /// White rounded box around a tile's leading icon or logo ([AppIconBox]'s default).
  static const double menuIconBox = 48;

  /// Smaller [menuIconBox]: profile menu rows (glyph: [iconMd]), payment card logos.
  static const double menuIconBoxSm = 40;

  // ── Components (M3 defaults) ──
  /// The one button height used app-wide (`AppButton` + Material buttons).
  static const double buttonHeight = 52;

  /// Round action slot in the chat composer (attach / send).
  static const double composerAction = 40;
  static const double inputHeight = 52; // design: text fields

  /// One line of field text (`AppTextStyles.input`: 14 px text on a 20 px line).
  static const double inputTextLine = 20;

  /// Leading / trailing icon inside a text field.
  static const double fieldIcon = iconSm;

  /// Round "clear text" badge inside a text field, and the cross on it.
  static const double fieldClearBadge = fieldIcon;
  static const double fieldClearGlyph = chevronGlyph;
  static const double otpBoxHeight = 56;

  /// Height of the typing cursor drawn in the active OTP box.
  static const double otpCursorHeight = 24;
  static const double appBarHeight = 64;

  /// App bar of a dashboard tab: title only, no back button, so just one
  /// title line (24) plus 12 above and below.
  static const double tabAppBarHeight = 48;

  /// Bottom nav total height incl. the system bottom inset (design 90 → 4px
  /// grid). Grows when the inset leaves less than [navigationBarContentHeight].
  static const double navigationBarHeight = 88;

  /// Room the bottom nav tabs need above the system inset
  /// (indicator + gap + icon + gap + label).
  static const double navigationBarContentHeight = 64;

  /// Active-tab indicator bar at the top of the bottom nav item.
  static const double navIndicatorWidth = 56;
  static const double navIndicatorHeight = 4;
  static const double listTileHeight = 56;
  static const double listTileHeightLg = 72;
  static const double chipHeight = 40; // design: time slots

  /// Calendar day cell (selected = black rounded square).
  static const double calendarDay = 40;

  /// Route timeline: stop dot diameter and connector width.
  static const double routeDot = 10;

  /// The location pin's height (its width follows the image's aspect ratio).
  static const double mapMarker = iconLg;

  /// The pickup / drop-off dots on every map (16 × 16).
  static const double mapStopMarker = iconXs;

  /// Driver's car on the map (its length; the image is about half as wide).
  static const double mapDriverMarker = iconXl;

  /// Widest a map label chip gets before its text is cut off.
  static const double mapLabelMaxWidth = 150;

  /// Route line on maps, in logical pixels (the maps SDK takes an int).
  static const int mapRouteWidth = 4;
  static const double routeLine = borderThin;
  static const double routeDash = 4; // dashed connector: dash / gap
  static const double routeDashGap = 3;
  static const double statusDot = 6;

  /// Logo at the top of auth screens.
  static const double authLogo = 84;

  /// Welcome intro artwork (362 × 215): scales to the screen width.
  static const double welcomeIntroAspectRatio = 362 / 215;

  /// Splash icon: matches the native splash (924 px launcher icon as @4x).
  static const double splashLogo = 231;

  /// Empty-state illustration box.
  static const double emptyStateImage = 240;

  /// Dialog artwork width (e.g. the signed-out-elsewhere illustration).
  static const double dialogIllustration = 160;

  /// Soft yellow circle behind badge artwork (chat empty state).
  static const double softCircle = 116;

  /// Chat empty-state icon inside [softCircle].
  static const double emptyChatIcon = 55;

  /// A content dialog (Ride Information) is at most this share of the
  /// screen height; its content scrolls past that.
  static const double dialogMaxHeightFactor = 0.7;

  /// A chat bubble is at most this share of the screen width.
  static const double chatBubbleWidthFactor = 0.75;

  /// A chat image's width; its height follows the image (portrait default).
  static const double chatImageWidth = 220;
  static const double chatImageDefaultAspectRatio = 3 / 4;

  /// Largest pinch-zoom of the full-screen image viewer.
  static const double imageViewerMaxScale = 4;
  static const double vehicleThumbWidth = 120; // design: trip card car image
  static const double vehicleThumbHeight = 80;

  /// Narrow screens: the car image and the fare each take at most this share
  /// of the vehicle row, so the vehicle name keeps room.
  static const double vehicleRowSideFactor = 0.3;
  static const double vehicleCardImageWidthFactor =
      0.55; // design: Choose your Ride car image

  /// Booking confirmation car image box (design: 265 × 170).
  static const double confirmationCarAspectRatio = 265 / 170;

  /// Trip details route map (design: 362 × 193).
  static const double tripMapAspectRatio = 362 / 193;

  /// Home map (design: 345 × 265).
  static const double homeMapAspectRatio = 345 / 265;

  /// Checkbox box (design: rounded square, inner fill when checked).
  static const double checkbox = iconMd;

  /// Round icon button (close / back): the minimum touch target.
  static const double circleButton = 44;

  /// Toast: ✕ tap area and its (smaller, quieter) glyph.
  static const Size toastCloseSize = Size.square(iconMd);
  static const double toastCloseGlyph = 12;

  /// Dialog icon badge: outer circle, inner ring, icon.
  static const double dialogBadge = 96;
  static const double dialogBadgeInner = 40;

  /// Modal sheet drag handle (Material 3 size, 32 × 4).
  static const double bottomSheetDragHandleWidth = 32;
  static const double bottomSheetDragHandleHeight = 4;

  /// Draggable sheet handle (design: black bar, 134 × 4).
  static const double draggableSheetHandleWidth = 134;
  static const double draggableSheetHandleHeight = 4;

  /// Draggable sheets over a map (fractions of the space they slide in):
  /// collapsed peek, resting size, fully open.
  static const double draggableSheetMin = 0.3;
  static const double draggableSheetInitial = 0.7;
  static const double draggableSheetMax = 1;

  /// `AppDetailRow` value: the share of the row it can always use, even
  /// beside a long label. Beside a short label it gets all the free space.
  static const double detailRowValueMinFraction = 0.4;
  static const double progressIndicatorSm = 16;
  static const double progressIndicatorMd = 24;
  static const double progressIndicatorLg = 48;
  static const double progressIndicatorXl = 88;

  /// Ring thickness of the [progressIndicatorXl] loader.
  static const double progressStrokeXl = 3;

  /// Logo inside the loading overlay's ring.
  static const double loadingOverlayLogo = 56;

  // ── Carousel ──

  /// Width of a carousel page, as a fraction of the carousel: the rest shows
  /// the edge of the next card.
  static const double carouselPageFraction = 0.9;

  // ── Borders ──
  static const double borderHairline = 0.5;
  static const double borderThin = 1;
  static const double borderThick = 2;
  static const double dividerThickness = 1;

  /// Focus ring / selected outline.
  static const double focusOutline = 2;

  // ── Content widths ──

  /// Max width of readable content (forms, text) on tablets / large screens.
  static const double maxContentWidth = 600;

  /// Blur sigma behind blocking overlays ([AppLoadingOverlay]).
  static const double backdropBlur = 6;
}
