#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <dispatch/dispatch.h>

// ModernSix 0.3.0 — iOS 6 lock-screen typography and prompt.
// This intentionally leaves the stock unlock control operational.

static UIColor *MSAccentColor(void) {
    return [UIColor colorWithRed:0.12 green:0.48 blue:0.88 alpha:1.0];
}

static void MSApplyAppearance(void) {
    UIColor *accent = MSAccentColor();
    [[UINavigationBar appearance] setTintColor:accent];
    [[UIToolbar appearance] setTintColor:accent];
    [[UITabBar appearance] setTintColor:accent];
    [[UISegmentedControl appearance] setTintColor:accent];
    NSLog(@"[ModernSix] Applied iOS 6-compatible accent styling");
}

// The iOS 6 lock screen is hosted by SBAwayView. Only bold UILabels
// whose content has the shape of a digital clock (H:MM / HH:MM).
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

@interface SBAwayView : UIView
@end

@interface SBAwayLockBar : UIView
- (void)setFontSize:(float)size;
@end

%hook SBAwayView
- (void)layoutSubviews {
    %orig;
    MSBoldClockLabels(self);
}
%end

// SBAwayLockBar is the iOS 6 slide-to-unlock control.
// Change its prompt, but do not hide or disable its touch mechanism.
%hook SBAwayLockBar
- (void)_setLabel:(id)label {
    %orig(@"Смахните вверх, чтобы открыть");
    [self setFontSize:16.0f];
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
