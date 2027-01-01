#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <dispatch/dispatch.h>
#import <objc/runtime.h>
#import <QuartzCore/QuartzCore.h>
#import <math.h>
#import <MediaPlayer/MediaPlayer.h>

static char MSUnlockPanKey;
static char MSUnlockSwipeKey;
static char MSPromptLabelKey;
static char MSDockGlassKey;
static char MSControlPanKey;
static char MSControlPanelKey;

static BOOL MSPreference(NSString *key, BOOL fallback) {
    CFPropertyListRef value = CFPreferencesCopyAppValue((CFStringRef)key, CFSTR("com.modernsix.tweak"));
    if (!value) return fallback;
    BOOL enabled = [(id)value boolValue];
    CFRelease(value);
    return enabled;
}

static UIColor *MSAccentColor(void) {
    return [UIColor colorWithRed:0.12 green:0.48 blue:0.88 alpha:1.0];
}

static void MSApplyAppearance(void) {
    UIColor *accent = MSAccentColor();
    [[UINavigationBar appearance] setTintColor:accent];
    [[UIToolbar appearance] setTintColor:accent];
    [[UITabBar appearance] setTintColor:accent];
    [[UISegmentedControl appearance] setTintColor:accent];
}

static BOOL MSLooksLikeClock(NSString *value) {
    if (![value isKindOfClass:[NSString class]]) return NO;
    NSArray *parts = [value componentsSeparatedByString:@":"];
    if ([parts count] != 2) return NO;
    if ([[parts objectAtIndex:0] length] < 1 ||
        [[parts objectAtIndex:0] length] > 2 ||
        [[parts objectAtIndex:1] length] != 2) return NO;
    NSCharacterSet *digits = [NSCharacterSet decimalDigitCharacterSet];
    return [[parts objectAtIndex:0] rangeOfCharacterFromSet:[digits invertedSet]].location == NSNotFound &&
           [[parts objectAtIndex:1] rangeOfCharacterFromSet:[digits invertedSet]].location == NSNotFound;
}

static void MSBoldClockLabels(UIView *view) {
    for (UIView *child in [view subviews]) {
        if ([child isKindOfClass:[UILabel class]]) {
            UILabel *label = (UILabel *)child;
            if (MSLooksLikeClock(label.text)) {
                if (MSPreference(@"boldClock", YES))
                    label.font = [UIFont boldSystemFontOfSize:label.font.pointSize];

                // Remove the stock opaque plate/frame behind the lock-screen clock.
                label.backgroundColor = [UIColor clearColor];
                label.opaque = NO;
                UIView *clockContainer = label.superview;
                if (clockContainer && clockContainer != view) {
                    clockContainer.backgroundColor = [UIColor clearColor];
                    clockContainer.opaque = NO;
                    clockContainer.layer.borderWidth = 0.0f;
                    clockContainer.layer.borderColor = [[UIColor clearColor] CGColor];
                    clockContainer.layer.shadowOpacity = 0.0f;
                    clockContainer.layer.cornerRadius = 0.0f;
                }
            }
        }
        MSBoldClockLabels(child);
    }
}

static void MSStyleDock(UIView *dock) {
    if (!MSPreference(@"glassDock", YES)) {
        UIView *existing = objc_getAssociatedObject(dock, &MSDockGlassKey);
        [existing removeFromSuperview];
        objc_setAssociatedObject(dock, &MSDockGlassKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        dock.backgroundColor = [UIColor clearColor];
        return;
    }
    UIView *glass = objc_getAssociatedObject(dock, &MSDockGlassKey);
    if (!glass) {
        glass = [[UIView alloc] initWithFrame:dock.bounds];
        glass.userInteractionEnabled = NO;
        glass.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.20];
        glass.layer.cornerRadius = 15.0f;
        glass.layer.borderWidth = 1.0f;
        glass.layer.borderColor = [[UIColor colorWithWhite:1.0 alpha:0.38] CGColor];
        glass.layer.masksToBounds = YES;
        [dock insertSubview:glass atIndex:0];
        objc_setAssociatedObject(dock, &MSDockGlassKey, glass,
                                 OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [glass release];
    }
    glass.frame = dock.bounds;
    [dock sendSubviewToBack:glass];
    dock.backgroundColor = [UIColor clearColor];
}

// iOS 6 SBIconView keeps the icon image and its gloss reflection in ivars.
// Look them up defensively so a missing ivar cannot crash SpringBoard.
static id MSObjectIvar(id object, const char *name) {
    if (!object) return nil;
    Ivar ivar = class_getInstanceVariable(object_getClass(object), name);
    if (!ivar) return nil;
    return object_getIvar(object, ivar);
}

static void MSApplyFlatIconStyle(UIView *iconView) {
    BOOL flat = MSPreference(@"flatIcons", YES);
    BOOL rounded = MSPreference(@"roundedIcons", YES);
    BOOL hideGloss = MSPreference(@"hideGloss", YES);
    UIImageView *iconImage = (UIImageView *)MSObjectIvar(iconView, "_iconImageView");
    UIImageView *reflection = (UIImageView *)MSObjectIvar(iconView, "_reflection");

    if ([iconImage isKindOfClass:[UIImageView class]]) {
        CGFloat side = MIN(iconImage.bounds.size.width, iconImage.bounds.size.height);
        iconImage.layer.cornerRadius = (flat && rounded && side > 0.0f) ? side * 0.20f : 0.0f;
        iconImage.layer.masksToBounds = (flat && rounded);
    }

    if ([reflection isKindOfClass:[UIImageView class]]) {
        reflection.hidden = (flat && hideGloss);
        reflection.alpha = (flat && hideGloss) ? 0.0f : 1.0f;
    }
}


static void MSControlButton(UIView *panel, NSString *title, CGFloat x, CGFloat y,
                            SEL action, id target) {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    button.frame = CGRectMake(x, y, 82.0f, 42.0f);
    button.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.16];
    button.layer.cornerRadius = 8.0f;
    button.layer.borderWidth = 1.0f;
    button.layer.borderColor = [[UIColor colorWithWhite:1.0 alpha:0.22] CGColor];
    [button setTitle:title forState:UIControlStateNormal];
    button.titleLabel.font = [UIFont boldSystemFontOfSize:12.0f];
    [button addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];
    [panel addSubview:button];
}

@interface MSControlPanel : UIView
@property(nonatomic, retain) UISlider *brightness;
@property(nonatomic, retain) UILabel *trackLabel;
- (void)brightnessChanged:(UISlider *)slider;
- (void)musicPlayPause;
- (void)musicNext;
- (void)musicPrevious;
- (void)closePanel;
@end

@implementation MSControlPanel
@synthesize brightness = _brightness;
@synthesize trackLabel = _trackLabel;

- (id)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor colorWithWhite:0.12 alpha:0.88];
        self.layer.cornerRadius = 14.0f;
        self.layer.borderWidth = 1.0f;
        self.layer.borderColor = [[UIColor colorWithWhite:1.0 alpha:0.28] CGColor];
        self.clipsToBounds = YES;

        UILabel *heading = [[UILabel alloc] initWithFrame:CGRectMake(12, 10, frame.size.width - 24, 25)];
        heading.text = @"Control Center";
        heading.textColor = [UIColor whiteColor];
        heading.backgroundColor = [UIColor clearColor];
        heading.font = [UIFont boldSystemFontOfSize:18];
        [self addSubview:heading];
        [heading release];

        UILabel *brightnessTitle = [[UILabel alloc] initWithFrame:CGRectMake(14, 43, 100, 20)];
        brightnessTitle.text = @"Яркость";
        brightnessTitle.textColor = [UIColor whiteColor];
        brightnessTitle.backgroundColor = [UIColor clearColor];
        brightnessTitle.font = [UIFont systemFontOfSize:13];
        [self addSubview:brightnessTitle];
        [brightnessTitle release];

        _brightness = [[UISlider alloc] initWithFrame:CGRectMake(14, 65, frame.size.width - 28, 30)];
        _brightness.minimumValue = 0.05f;
        _brightness.maximumValue = 1.0f;
        _brightness.value = [UIScreen mainScreen].brightness;
        [_brightness addTarget:self action:@selector(brightnessChanged:) forControlEvents:UIControlEventValueChanged];
        [self addSubview:_brightness];

        CGFloat start = 12.0f;
        CGFloat gap = (frame.size.width - 24.0f - 3.0f * 82.0f) / 2.0f;
        MSControlButton(self, @"Назад", start, 110, @selector(musicPrevious), self);
        MSControlButton(self, @"Play / Pause", start + 82 + gap, 110, @selector(musicPlayPause), self);
        MSControlButton(self, @"Далее", start + 2 * (82 + gap), 110, @selector(musicNext), self);

        _trackLabel = [[UILabel alloc] initWithFrame:CGRectMake(12, 162, frame.size.width - 24, 22)];
        _trackLabel.text = @"Управление музыкой";
        _trackLabel.textColor = [UIColor colorWithWhite:1 alpha:0.8];
        _trackLabel.backgroundColor = [UIColor clearColor];
        _trackLabel.font = [UIFont systemFontOfSize:12];
        _trackLabel.textAlignment = NSTextAlignmentCenter;
        [self addSubview:_trackLabel];

        UIButton *close = [UIButton buttonWithType:UIButtonTypeCustom];
        close.frame = CGRectMake(frame.size.width - 74, frame.size.height - 38, 62, 28);
        [close setTitle:@"Закрыть" forState:UIControlStateNormal];
        close.titleLabel.font = [UIFont systemFontOfSize:12];
        [close addTarget:self action:@selector(closePanel) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:close];
    }
    return self;
}
- (void)brightnessChanged:(UISlider *)slider {
    [UIScreen mainScreen].brightness = slider.value;
}
- (void)musicPlayPause { MPMusicPlayerController *player = [MPMusicPlayerController systemMusicPlayer]; if (player.playbackState == MPMusicPlaybackStatePlaying) [player pause]; else [player play]; }
- (void)musicNext { [[MPMusicPlayerController systemMusicPlayer] skipToNextItem]; }
- (void)musicPrevious { [[MPMusicPlayerController systemMusicPlayer] skipToPreviousItem]; }
- (void)closePanel { [UIView animateWithDuration:0.25 animations:^{ self.alpha = 0.0f; } completion:^(BOOL done) { [self removeFromSuperview]; }]; }
- (void)dealloc {
    [_brightness release];
    [_trackLabel release];
    [super dealloc];
}
@end

static void MSToggleControlPanel(UIView *host) {
    if (!MSPreference(@"controlCenter", YES)) return;
    MSControlPanel *panel = objc_getAssociatedObject(host, &MSControlPanelKey);
    if (panel && panel.superview) {
        [panel removeFromSuperview];
        objc_setAssociatedObject(host, &MSControlPanelKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        return;
    }
    CGFloat width = MIN(host.bounds.size.width - 24.0f, 340.0f);
    CGFloat height = 220.0f;
    panel = [[MSControlPanel alloc] initWithFrame:CGRectMake((host.bounds.size.width - width) / 2.0f,
                                                             host.bounds.size.height - height - 12.0f,
                                                             width, height)];
    panel.alpha = 0.0f;
    [host addSubview:panel];
    objc_setAssociatedObject(host, &MSControlPanelKey, panel, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    [UIView animateWithDuration:0.25 animations:^{ panel.alpha = 1.0f; }];
    [panel release];
}

@interface SBAwayController : NSObject
+ (id)sharedAwayController;
- (void)attemptUnlock;
- (void)attemptUnlockFromSource:(int)source;
- (void)unlockWithSound:(BOOL)sound;
- (BOOL)isLocked;
- (BOOL)isDimmed;
@end

@interface SpringBoard : UIApplication
- (void)resetIdleTimerAndUndim:(BOOL)undim;
@end

@interface SBAwayDateView : UIView
@end

@interface SBAwayView : UIView
- (void)ms_handleSwipeUp:(UIPanGestureRecognizer *)gesture;
- (void)ms_handleSwipeGesture:(UISwipeGestureRecognizer *)gesture;
@end

static void MSClearClockView(UIView *view) {
    if (![view isKindOfClass:[UIView class]]) return;
    view.backgroundColor = [UIColor clearColor];
    view.opaque = NO;
    view.layer.backgroundColor = [[UIColor clearColor] CGColor];
    view.layer.borderWidth = 0.0f;
    view.layer.borderColor = [[UIColor clearColor] CGColor];
    view.layer.shadowOpacity = 0.0f;
    view.layer.cornerRadius = 0.0f;
}

static void MSPerformSwipeUnlock(void) {
    SBAwayController *controller = [%c(SBAwayController) sharedAwayController];
    if (!controller) return;

    BOOL wasLocked = [controller isLocked];
    BOOL wasDimmed = [controller isDimmed];
    NSLog(@"[ModernSix] swipe unlock requested locked=%d dimmed=%d", wasLocked, wasDimmed);
    if (!wasLocked && !wasDimmed) return;

    SpringBoard *springboard = (SpringBoard *)[UIApplication sharedApplication];
    if ([springboard respondsToSelector:@selector(resetIdleTimerAndUndim:)])
        [springboard resetIdleTimerAndUndim:YES];

    if ([controller respondsToSelector:@selector(attemptUnlockFromSource:)])
        [controller attemptUnlockFromSource:0];
    else if ([controller respondsToSelector:@selector(attemptUnlock)])
        [controller attemptUnlock];

    if ([controller respondsToSelector:@selector(unlockWithSound:)])
        [controller unlockWithSound:NO];
}

@interface SBAwayLockBar : UIView
@end

@interface SBDockView : UIView
@end

%hook SBAwayLockBar
- (void)layoutSubviews {
    %orig;
    self.hidden = MSPreference(@"swipeUnlock", YES);
}
%end

%hook SBAwayDateView
- (void)layoutSubviews {
    %orig;
    MSClearClockView(self);
    MSClearClockView((UIView *)MSObjectIvar(self, "_timeLabel"));
    MSClearClockView((UIView *)MSObjectIvar(self, "_dateAndTetheringLabel"));
}
%end

%hook SBAwayView
- (void)layoutSubviews {
    %orig;
    MSBoldClockLabels(self);

    BOOL swipeEnabled = MSPreference(@"swipeUnlock", YES);
    UILabel *prompt = objc_getAssociatedObject(self, &MSPromptLabelKey);
    if (!swipeEnabled) {
        prompt.hidden = YES;
        return;
    }
    if (!prompt) {
        prompt = [[UILabel alloc] initWithFrame:CGRectZero];
        prompt.text = @"Смахните вверх, чтобы открыть";
        prompt.font = [UIFont systemFontOfSize:16.0f];
        prompt.textColor = [UIColor whiteColor];
        prompt.backgroundColor = [UIColor clearColor];
        prompt.textAlignment = NSTextAlignmentCenter;
        prompt.shadowColor = [UIColor colorWithWhite:0.0 alpha:0.65];
        prompt.shadowOffset = CGSizeMake(0.0f, 1.0f);
        prompt.userInteractionEnabled = NO;
        [self addSubview:prompt];
        objc_setAssociatedObject(self, &MSPromptLabelKey, prompt,
                                 OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [prompt release];
    }
    prompt.hidden = NO;
    prompt.frame = CGRectMake(8.0f, self.bounds.size.height - 48.0f,
                              self.bounds.size.width - 16.0f, 28.0f);

    if (!objc_getAssociatedObject(self, &MSUnlockPanKey)) {
        UIPanGestureRecognizer *pan =
            [[UIPanGestureRecognizer alloc] initWithTarget:self
                                                    action:@selector(ms_handleSwipeUp:)];
        pan.minimumNumberOfTouches = 1;
        pan.maximumNumberOfTouches = 1;
        pan.cancelsTouchesInView = NO;
        pan.delegate = (id<UIGestureRecognizerDelegate>)self;
        [self addGestureRecognizer:pan];
        objc_setAssociatedObject(self, &MSUnlockPanKey, pan,
                                 OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [pan release];
    }

    if (!objc_getAssociatedObject(self, &MSUnlockSwipeKey)) {
        UISwipeGestureRecognizer *swipe =
            [[UISwipeGestureRecognizer alloc] initWithTarget:self
                                                      action:@selector(ms_handleSwipeGesture:)];
        swipe.direction = UISwipeGestureRecognizerDirectionUp;
        swipe.numberOfTouchesRequired = 1;
        swipe.cancelsTouchesInView = NO;
        swipe.delegate = (id<UIGestureRecognizerDelegate>)self;
        [self addGestureRecognizer:swipe];
        objc_setAssociatedObject(self, &MSUnlockSwipeKey, swipe,
                                 OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [swipe release];
    }
}

%new
- (void)ms_handleSwipeUp:(UIPanGestureRecognizer *)gesture {
    if (!MSPreference(@"swipeUnlock", YES)) return;
    if (gesture.state != UIGestureRecognizerStateEnded) return;
    CGPoint movement = [gesture translationInView:self];
    if (movement.y > -28.0 || fabs(movement.y) < fabs(movement.x) * 1.10) return;
    NSLog(@"[ModernSix] pan swipe recognized dy=%f dx=%f", movement.y, movement.x);
    MSPerformSwipeUnlock();
}

%new
- (void)ms_handleSwipeGesture:(UISwipeGestureRecognizer *)gesture {
    if (!MSPreference(@"swipeUnlock", YES)) return;
    if (gesture.state != UIGestureRecognizerStateEnded) return;
    NSLog(@"[ModernSix] swipe recognizer fired");
    MSPerformSwipeUnlock();
}

%new
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer
 shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer {
    UIGestureRecognizer *pan = objc_getAssociatedObject(self, &MSUnlockPanKey);
    UIGestureRecognizer *swipe = objc_getAssociatedObject(self, &MSUnlockSwipeKey);
    return gestureRecognizer == pan || otherGestureRecognizer == pan ||
           gestureRecognizer == swipe || otherGestureRecognizer == swipe;
}
%end

%hook SBIconController
- (void)viewDidAppear:(BOOL)animated {
    %orig;
    UIView *host = [self view];
    if (!objc_getAssociatedObject(host, &MSControlPanKey)) {
        UISwipeGestureRecognizer *swipe = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(ms_controlCenterSwipe:)];
        swipe.direction = UISwipeGestureRecognizerDirectionUp;
        [host addGestureRecognizer:swipe];
        objc_setAssociatedObject(host, &MSControlPanKey, swipe, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [swipe release];
    }
}
%new
- (void)ms_controlCenterSwipe:(UISwipeGestureRecognizer *)gesture {
    MSToggleControlPanel([self view]);
}
%end

%hook SBDockView
- (void)layoutSubviews {
    %orig;
    MSStyleDock(self);
}
%end

// iOS 6 icon views are reused by SpringBoard; reapply styling after each layout.
%hook SBIconView
- (void)layoutSubviews {
    %orig;
    MSApplyFlatIconStyle((UIView *)self);
}
%end

%ctor {
    @autoreleasepool {
        NSString *version = [[UIDevice currentDevice] systemVersion];
        NSString *bundleID = [[NSBundle mainBundle] bundleIdentifier];
        if ([bundleID isEqualToString:@"com.apple.springboard"] &&
            [version hasPrefix:@"6."]) {
            NSLog(@"[ModernSix] Loaded on SpringBoard (iOS %@)", version);
            dispatch_async(dispatch_get_main_queue(), ^{
                MSApplyAppearance();
            });
        }
    }
}
