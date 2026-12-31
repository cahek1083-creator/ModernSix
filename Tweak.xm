#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <dispatch/dispatch.h>
#import <objc/runtime.h>
#import <QuartzCore/QuartzCore.h>
#import <math.h>

static char MSUnlockPanKey;
static char MSPromptLabelKey;
static char MSDockGlassKey;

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
    if (!MSPreference(@"boldClock", YES)) return;
    for (UIView *child in [view subviews]) {
        if ([child isKindOfClass:[UILabel class]]) {
            UILabel *label = (UILabel *)child;
            if (MSLooksLikeClock(label.text)) {
                label.font = [UIFont boldSystemFontOfSize:label.font.pointSize];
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

@interface SBAwayController : NSObject
+ (id)sharedAwayController;
- (void)attemptUnlock;
- (BOOL)isLocked;
@end

@interface SBAwayView : UIView
- (void)ms_handleSwipeUp:(UIPanGestureRecognizer *)gesture;
@end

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
        prompt.textAlignment = UITextAlignmentCenter;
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
        pan.cancelsTouchesInView = YES;
        [self addGestureRecognizer:pan];
        objc_setAssociatedObject(self, &MSUnlockPanKey, pan,
                                 OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [pan release];
    }
}

%new
- (void)ms_handleSwipeUp:(UIPanGestureRecognizer *)gesture {
    if (!MSPreference(@"swipeUnlock", YES)) return;
    if (gesture.state != UIGestureRecognizerStateEnded) return;
    CGPoint movement = [gesture translationInView:self];
    if (movement.y > -65.0 || fabs(movement.y) < fabs(movement.x) * 1.25) return;

    SBAwayController *controller = [%c(SBAwayController) sharedAwayController];
    if (![controller isLocked]) return;
    if ([controller respondsToSelector:@selector(attemptUnlock)]) {
        [controller attemptUnlock];
    }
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
    MSApplyFlatIconStyle(self);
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
