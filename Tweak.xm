#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>

// ModernSix 0.2.0: conservative UIKit appearance pass.
// Only uses public UIKit appearance APIs available on iOS 6.

static UIColor *MSAccentColor(void) {
    return [UIColor colorWithRed:0.12 green:0.48 blue:0.88 alpha:1.0];
}

static void MSApplyAppearance(void) {
    UIColor *accent = MSAccentColor();

    // These appearance proxies are supported by the iOS 6 UIKit SDK.
    [[UINavigationBar appearance] setTintColor:accent];
    [[UIToolbar appearance] setTintColor:accent];
    [[UITabBar appearance] setTintColor:accent];
    [[UISegmentedControl appearance] setTintColor:accent];

    NSLog(@"[ModernSix] Applied iOS 6-compatible accent styling");
}

%ctor {
    @autoreleasepool {
        if ([[[NSBundle mainBundle] bundleIdentifier] isEqualToString:@"com.apple.springboard"]) {
            NSLog(@"[ModernSix] Loaded on SpringBoard (iOS %@)",
                  [[UIDevice currentDevice] systemVersion]);
            dispatch_async(dispatch_get_main_queue(), ^{
                MSApplyAppearance();
            });
        }
    }
}
