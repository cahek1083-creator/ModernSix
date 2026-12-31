#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <dispatch/dispatch.h>
#import <objc/runtime.h>

static char MSUnlockPanKey;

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
                label.font = [UIFont boldSystemFontOfSize:label.font.pointSize];
            }
        }
        MSBoldClockLabels(child);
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

// Hide only the legacy slider view. The upward gesture below replaces its
// interaction and asks the original iOS 6 away controller to begin unlocking.
%hook SBAwayLockBar
- (void)layoutSubviews {
    %orig;
    self.hidden = YES;
}
%end

%hook SBAwayView
- (void)layoutSubviews {
    %orig;
    MSBoldClockLabels(self);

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
    if (gesture.state != UIGestureRecognizerStateEnded) return;

    CGPoint movement = [gesture translationInView:self];
    if (movement.y > -65.0 || fabs(movement.y) < fabs(movement.x) * 1.25) return;

    SBAwayController *controller = [%c(SBAwayController) sharedAwayController];
    if (![controller isLocked]) return;

    // attemptUnlock follows the stock iOS 6 unlock flow, including passcode UI.
    if ([controller respondsToSelector:@selector(attemptUnlock)]) {
        [controller attemptUnlock];
    }
}
%end

%ctor {
    @autoreleasepool {
        NSString *version = [[UIDevice currentDevice] systemVersion];
        NSString *bundleID = [[NSBundle mainBundle] bundleIdentifier];
        if ([bundleID isEqualToString:@"com.apple.springboard"] &&
            [version hasPrefix:@"6."]) {
            NSLog(@"[ModernSix] Lock screen swipe-up enabled on iOS %@", version);
            dispatch_async(dispatch_get_main_queue(), ^{
                MSApplyAppearance();
            });
        }
    }
}
