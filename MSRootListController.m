#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>

@interface MSRootListController : PSListController
@end

@implementation MSRootListController

- (NSArray *)specifiers {
    if (!_specifiers) {
        NSMutableArray *items = [NSMutableArray array];

        PSSpecifier *appearance = [PSSpecifier groupSpecifierWithName:@"Внешний вид"];
        [items addObject:appearance];

        PSSpecifier *flat = [PSSpecifier preferenceSpecifierNamed:@"Плоские иконки"
            target:self set:@selector(setPreferenceValue:specifier:)
            get:@selector(readPreferenceValue:) detail:nil
            cell:PSSwitchCell edit:nil];
        [flat setProperty:@"flatIcons" forKey:@"key"];
        [flat setProperty:@YES forKey:@"default"];
        [flat setProperty:@"com.modernsix.tweak" forKey:@"defaults"];
        [items addObject:flat];

        PSSpecifier *gloss = [PSSpecifier preferenceSpecifierNamed:@"Убирать блики"
            target:self set:@selector(setPreferenceValue:specifier:)
            get:@selector(readPreferenceValue:) detail:nil
            cell:PSSwitchCell edit:nil];
        [gloss setProperty:@"hideGloss" forKey:@"key"];
        [gloss setProperty:@YES forKey:@"default"];
        [gloss setProperty:@"com.modernsix.tweak" forKey:@"defaults"];
        [items addObject:gloss];

        PSSpecifier *round = [PSSpecifier preferenceSpecifierNamed:@"Скруглять иконки"
            target:self set:@selector(setPreferenceValue:specifier:)
            get:@selector(readPreferenceValue:) detail:nil
            cell:PSSwitchCell edit:nil];
        [round setProperty:@"roundedIcons" forKey:@"key"];
        [round setProperty:@YES forKey:@"default"];
        [round setProperty:@"com.modernsix.tweak" forKey:@"defaults"];
        [items addObject:round];

        PSSpecifier *dockGroup = [PSSpecifier groupSpecifierWithName:@"Док"];
        [items addObject:dockGroup];

        PSSpecifier *dock = [PSSpecifier preferenceSpecifierNamed:@"Стеклянный док"
            target:self set:@selector(setPreferenceValue:specifier:)
            get:@selector(readPreferenceValue:) detail:nil
            cell:PSSwitchCell edit:nil];
        [dock setProperty:@"glassDock" forKey:@"key"];
        [dock setProperty:@YES forKey:@"default"];
        [dock setProperty:@"com.modernsix.tweak" forKey:@"defaults"];
        [items addObject:dock];

        PSSpecifier *lockGroup = [PSSpecifier groupSpecifierWithName:@"Экран блокировки"];
        [items addObject:lockGroup];

        PSSpecifier *clock = [PSSpecifier preferenceSpecifierNamed:@"Жирные часы"
            target:self set:@selector(setPreferenceValue:specifier:)
            get:@selector(readPreferenceValue:) detail:nil
            cell:PSSwitchCell edit:nil];
        [clock setProperty:@"boldClock" forKey:@"key"];
        [clock setProperty:@YES forKey:@"default"];
        [clock setProperty:@"com.modernsix.tweak" forKey:@"defaults"];
        [items addObject:clock];

        PSSpecifier *swipe = [PSSpecifier preferenceSpecifierNamed:@"Свайп вверх для открытия"
            target:self set:@selector(setPreferenceValue:specifier:)
            get:@selector(readPreferenceValue:) detail:nil
            cell:PSSwitchCell edit:nil];
        [swipe setProperty:@"swipeUnlock" forKey:@"key"];
        [swipe setProperty:@YES forKey:@"default"];
        [swipe setProperty:@"com.modernsix.tweak" forKey:@"defaults"];
        [items addObject:swipe];


        PSSpecifier *ccGroup = [PSSpecifier groupSpecifierWithName:@"Control Center"];
        [items addObject:ccGroup];

        PSSpecifier *cc = [PSSpecifier preferenceSpecifierNamed:@"Включить Control Center"
            target:self set:@selector(setPreferenceValue:specifier:)
            get:@selector(readPreferenceValue:) detail:nil
            cell:PSSwitchCell edit:nil];
        [cc setProperty:@"controlCenter" forKey:@"key"];
        [cc setProperty:@YES forKey:@"default"];
        [cc setProperty:@"com.modernsix.tweak" forKey:@"defaults"];
        [items addObject:cc];

        _specifiers = [items copy];
    }
    return _specifiers;
}

@end
