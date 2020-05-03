//
//  BSAppDelegate.m
//  SpeechTimerHD
//
//  Created by Sasmito Adibowo on 20-06-13.
//
//

#import "Flurry.h"
#import "BSPangaturKeluwihan.h"
#import "FoundationAdditions.h"
#import "SpeechTimerConstants.h"
#import "BSUserInterfaceDefaults.h"
#import "BSSpeechTimerAppDelegateIOS.h"
#import "BSAdvertisingManager.h"
#import "BSSpeechTimerDataController.h"

#import "BSSpeechTimerAppDelegateLogic.h"
#import "BSSpeechTimerViewController_Ext.h"
#import "BSSpeechTimerMotionHandler.h"

#import "BSSpeechTimerMainScreenSceneDelegate.h"
#import "BSTimerDisplaySceneDelegate.h"

NSString* const BSSpeechTimerFlurryAnalyticsID = @"35f99c46e2fe183637eef45e85176148";


NSString* const BSSpeechTimerAppDelegateRestorationBundleVersionKey = @"com.basilsalad.speechtimer.restore.bundle-version";

NSString* const BSSpeechTimerAppDelegateRestorationMainSceneActivityTypeKey = @"com.basilsalad.speechtimer.restore.main-scene.activity-type";

NSString* const BSSpeechTimerAppDelegateRestorationMainSceneActivityUserInfoKey = @"com.basilsalad.speechtimer.restore.main-scene.activity-info";


@interface BSSpeechTimerAppDelegateIOS ()


@property (nonatomic,strong) UIManagedDocument* document;
// hosts windows that are not in the primary screen.
@property (nonatomic,strong) NSMutableArray* externalWindows;


@property (nonatomic) BOOL applicationWantsToCrash;

@property (nonatomic, strong, nullable) NSUserActivity* stateRestorationActivity;


@property (nonatomic, strong, readonly) BSSpeechTimerDataController* speechTimerDataController;

// The scene delegate is only used for iOS 12 and earlier.
@property (nonatomic, strong, readonly) BSSpeechTimerMainScreenSceneDelegate* mainScreenSceneDelegate;

@property (nonatomic, strong, readonly) NSMapTable<UIScreen*, id<BSBackwardCompatibleSceneDelegate>>* externalDisplaySceneDelegates;
@end

@implementation BSSpeechTimerAppDelegateIOS {
}


- (void)setupScreenConnectionNotificationHandlers
{
    NSNotificationCenter* center = [NSNotificationCenter defaultCenter];
    
    [center addObserver:self selector:@selector(handleScreenConnectNotification:)
                   name:UIScreenDidConnectNotification object:nil];
    [center addObserver:self selector:@selector(handleScreenDisconnectNotification:)
                   name:UIScreenDidDisconnectNotification object:nil];

    UIScreen* mainScreen = [UIScreen mainScreen];
    
    [[UIScreen screens] enumerateObjectsUsingBlock:^(UIScreen* screen, NSUInteger idx, BOOL *stop) {
        if (screen == mainScreen) {
            return;
        }
        NSNotification* connectNotification = [NSNotification notificationWithName:UIScreenDidConnectNotification object:screen];
        [self handleScreenConnectNotification:connectNotification];
    }];

}



-(BOOL) setupExternalWindowForScreen:(UIScreen*) newScreen
{
//    NSMutableArray* externalWindows = self.externalWindows;
//    for (UIWindow* existingWindow in externalWindows) {
//        if (existingWindow.screen == newScreen) {
//            existingWindow.hidden = NO;
//            return NO;
//        }
//    }
//    BSSpeechTimerLogic* timerLogic = _speechTimerDataController.speechTimerLogic;
//    newScreen.overscanCompensation = UIScreenOverscanCompensationInsetBounds;
//    UIWindow* secondWindow = [self newWindowForScreen:newScreen];
//    BSSpeechTimerViewController_Ext* ctrl = [BSSpeechTimerViewController_Ext new];
//    // TODO: test this
//    ctrl.delegate = self;
//    ctrl.speechTimerLogic = timerLogic;
//    secondWindow.rootViewController = ctrl;
//
//    [externalWindows addObject:secondWindow];
//    secondWindow.hidden = NO;
    return YES;
}

#pragma mark Factories

//-(UIWindow*) newWindowForScreen:(UIScreen*) screen
//{
//    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
//
//    UIWindow* window = [[UIWindow alloc] initWithFrame:[screen bounds]];
//    window.screen = screen;
//    window.backgroundColor = params[@"defaultBackgroundColor"];
//    window.opaque = YES;
//
//    // Override point for customization after application launch.
//    window.tintColor = params[@"tintColor"];
//    return window;
//}


#pragma mark Notification Handlers

- (void)handleScreenConnectNotification:(NSNotification*)aNotification
{
    UIScreen* newScreen = [aNotification object];
    if (![newScreen isKindOfClass:[UIScreen class]]) {
        return;
    }
    id<BSBackwardCompatibleSceneDelegate> sceneDelegate = [self.externalDisplaySceneDelegates objectForKey:newScreen];
    if (!sceneDelegate) {
        sceneDelegate = [BSTimerDisplaySceneDelegate new];
        [sceneDelegate setupWindowForScreen:newScreen stateRestorationActivity:nil];
        [self.externalDisplaySceneDelegates setObject:sceneDelegate forKey:newScreen];
    }
}


- (void)handleScreenDisconnectNotification:(NSNotification*)aNotification
{
    UIScreen* disconnectedScreen = [aNotification object];
    if (![disconnectedScreen isKindOfClass:[UIScreen class]]) {
        return;
    }
    id<BSBackwardCompatibleSceneDelegate> sceneDelegate = [self.externalDisplaySceneDelegates objectForKey:disconnectedScreen];
    [sceneDelegate cleanupWindow];
    [self.externalDisplaySceneDelegates removeObjectForKey:disconnectedScreen];
}


-(void) handleShouldSave:(NSNotification*) notification
{
    [_speechTimerDataController autosaveWithCompletionHandler:^(BOOL success) {
        DDLogDebug(@"Autosave success: %@",@(success));
    }];
}


-(void) featureValidation:(NSNotification*) notification
{
    NSDictionary* userInfo = notification.userInfo;
    NSString* featureID = userInfo[BSFMFeatureIDKey];
    if ([BSSpeechTimerInAppCustomSpeechTypesProductID isEqual:featureID]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if ([userInfo[BSFMFeatureEnabledKey] boolValue]) {
                [[BSAdvertisingManager defaultInstance] stopAdvertising];
            } else {
                [[BSAdvertisingManager defaultInstance] startAdvertising];
            }
        });
    }
}

#pragma mark Property Access



-(NSMutableArray *)externalWindows
{
    if (!_externalWindows) {
        _externalWindows = [NSMutableArray new];
    }
    return _externalWindows;
}



@synthesize speechTimerDataController = _speechTimerDataController;

-(BSSpeechTimerDataController *)speechTimerDataController {
    if (!_speechTimerDataController) {
        _speechTimerDataController = [BSSpeechTimerDataController new];
    }
    return _speechTimerDataController;
}


@synthesize mainScreenSceneDelegate = _mainScreenSceneDelegate;


-(BSSpeechTimerMainScreenSceneDelegate *)mainScreenSceneDelegate
{
    if (!_mainScreenSceneDelegate) {
        _mainScreenSceneDelegate = [BSSpeechTimerMainScreenSceneDelegate new];
    }
    return _mainScreenSceneDelegate;
}

@synthesize externalDisplaySceneDelegates = _externalDisplaySceneDelegates;


-(NSMapTable<UIScreen*, id<BSBackwardCompatibleSceneDelegate>>*) externalDisplaySceneDelegates
{
    if (!_externalDisplaySceneDelegates) {
        _externalDisplaySceneDelegates = [NSMapTable strongToStrongObjectsMapTable];
    }
    return _externalDisplaySceneDelegates;
}


// MARK: - UIApplicationDelegate

- (BOOL)application:(UIApplication *)application willFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
    [self applicationWillFinishLaunching];
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(featureValidation:) name:BSFMFeatureValidationNotification object:nil];


    return YES;
}


- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
    [self applicationDidFinishLaunching];
    // we're using CrashLytics here
    [Flurry setCrashReportingEnabled:NO];
    [Flurry startSession:BSSpeechTimerFlurryAnalyticsID];
    const BOOL poseForLaunchImage = [[BSUserInterfaceDefaults defaultInstance][@"poseForLaunchImage"] boolValue];
    
    BSSpeechTimerDataController* ctrl = self.speechTimerDataController;
    [BSSpeechTimerMainScreenSceneDelegate setDataController:ctrl];
    
    
    // There have been instances that the iCloud container is not ready yet and returns nil on configurePersistentCoordinator without reporting an error.
    // Hence we need to just re-try opening the data file a few times.
    int __block dataOpenTryCount = 3;
    void __block (^dataControllerOpenCompletionBlock)(BOOL) = nil;
    void (^dataControllerOpenCompletionHandler)(BOOL) = ^(BOOL success) {
        if (success) {
            dataControllerOpenCompletionBlock = nil;

            NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
            [nc addObserver:self selector:@selector(handleShouldSave:) name:BSSpeechTimerShouldSaveNotification object:nil];
            
//            if (!poseForLaunchImage) {
//                [ctrl.speechTimerLogic wakeUp];
//            }
            
            [nc postNotificationName:BSSpeechTimerDataAvailableNotification object:ctrl];
            [BSSpeechTimerMotionHandler defaultInstance];
        } else {
            dataOpenTryCount--;
            if (dataOpenTryCount > 0) {
                DDLogDebug(@"Retrying data open with try count: %d",(int) dataOpenTryCount);
                [ctrl openWithCompletionHandler:dataControllerOpenCompletionBlock];
            } else {
                [Flurry logEvent:BSAnalyticsBeaconDataOpenFailOnLaunch];
                
                dataControllerOpenCompletionBlock = nil;
                UIApplication* app = [UIApplication sharedApplication];
                [app ignoreSnapshotOnNextApplicationLaunch];
                self.applicationWantsToCrash = YES;
                
                UIAlertController* alertCtrl = [UIAlertController alertControllerWithTitle:NSLocalizedString(@"Data Load Failure", @"Error") message:NSLocalizedString(@"Speech Timer failed to open its data storage. If this persists, please re-install Speech Timer.", @"Error") preferredStyle:UIAlertControllerStyleAlert];
                
                [alertCtrl addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Exit Application", @"Quit Button") style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
                    NSLog(@"Crashing due to data file open failure.");
                    exit(3);
                }]];
                //[self.window.rootViewController presentViewController:alertCtrl animated:YES completion:nil];
            }
        }
    };
    dataControllerOpenCompletionBlock = dataControllerOpenCompletionHandler;
    [ctrl openWithCompletionHandler:dataControllerOpenCompletionBlock];
    
    if (@available(iOS 13.0, *)) {
        // iOS 13 would use UISceneSession – leave this empty
        DDLogDebug(@"Less than iOS 13 – would not setup main window.");
    } else {
        [self.mainScreenSceneDelegate setupWindowForScreen:[UIScreen mainScreen] stateRestorationActivity:self.stateRestorationActivity];
        [self setupScreenConnectionNotificationHandlers];
    }
    

    if (!poseForLaunchImage) {
        dispatch_async(dispatch_get_main_queue(), ^{
            BSFMValidateFeature(BSSpeechTimerInAppCustomSpeechTypesProductID,BSFMPurchaseInteractionOptionNone,^(BOOL featureValid){
#ifndef BETA_VERSION
                dispatch_async(dispatch_get_main_queue(), ^{
                    BSAdvertisingManager* mgr = [BSAdvertisingManager defaultInstance];
                    if (featureValid) {
                        [mgr stopAdvertising];
                    } else {
                        [mgr startAdvertising];
                    }
                });
#endif
            });
        });
    }

    return YES;
}

- (void)application:(UIApplication *)application didReceiveLocalNotification:(UILocalNotification *)notification
{
    NSDictionary* userInfo = notification.userInfo;
    if ([userInfo[BSSpeechTimerRetentionMessageKey] boolValue]) {
        [Flurry logEvent:BSAnalyticsBeaconRetentionMessageLaunch];
    }
}


- (void)applicationWillResignActive:(UIApplication *)application
{
    // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
    // Use this method to pause ongoing tasks, disable timers, and throttle down OpenGL ES frame rates. Games should use this method to pause the game.
    DDLogDebug(@"Will resign active");
}

- (void)applicationDidEnterBackground:(UIApplication *)application
{
    // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later. 
    // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
    DDLogDebug(@"Did Enter Background");

}

- (void)applicationWillEnterForeground:(UIApplication *)application
{
    // Called as part of the transition from the background to the inactive state; here you can undo many of the changes made on entering the background.
}

- (void)applicationDidBecomeActive:(UIApplication *)application
{
    // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
     DDLogDebug(@"Did Become Active");
}

- (void)applicationWillTerminate:(UIApplication *)application
{
    // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
    [_speechTimerDataController autosaveWithCompletionHandler:^(BOOL success) {
        DDLogDebug(@"Autosave success: %@",@(success));
    }];
}

- (BOOL)application:(UIApplication *)application shouldSaveApplicationState:(NSCoder *)coder
{
    if (self.applicationWantsToCrash) {
        return NO;
    }
    return YES;
}

- (BOOL)application:(UIApplication *)application shouldSaveSecureApplicationState:(NSCoder *)coder;
{
    if (self.applicationWantsToCrash) {
        return NO;
    }
    return YES;
}

- (BOOL)application:(UIApplication *)application shouldRestoreApplicationState:(NSCoder *)coder
{
    if ([[BSUserInterfaceDefaults defaultInstance][@"poseForLaunchImage"] boolValue]) {
        return NO;
    }
    
    // check if the bundle IDs differ. if it is, don't restore state.
    NSBundle* mainBundle = [NSBundle mainBundle];
    NSString* bundleVersion = [mainBundle objectForInfoDictionaryKey:(__bridge id)kCFBundleVersionKey];
    NSString* savedBundleVersion = [coder decodeObjectForKey:BSSpeechTimerAppDelegateRestorationBundleVersionKey];
    BOOL shouldRestore = [bundleVersion isEqual:savedBundleVersion];
    if (!shouldRestore) {
        return NO;
    }
    
    return shouldRestore;
}

- (BOOL)application:(UIApplication *)application shouldRestoreSecureApplicationState:(NSCoder *)coder;
{
    // check if the bundle IDs differ. if it is, don't restore state.
    NSBundle* mainBundle = [NSBundle mainBundle];
    NSString* bundleVersion = [mainBundle objectForInfoDictionaryKey:(__bridge id)kCFBundleVersionKey];
    NSString* savedBundleVersion = [coder decodeObjectOfClass:[NSString class] forKey:BSSpeechTimerAppDelegateRestorationBundleVersionKey];
    BOOL shouldRestore = [bundleVersion isEqual:savedBundleVersion];
    if (!shouldRestore) {
        return NO;
    }

    return NO;
}

- (void)application:(UIApplication *)application willEncodeRestorableStateWithCoder:(NSCoder *)coder
{
    NSBundle* mainBundle = [NSBundle mainBundle];
    NSString* bundleVersion = [mainBundle objectForInfoDictionaryKey:(__bridge id)kCFBundleVersionKey];
    if (bundleVersion) {
        [coder encodeObject:bundleVersion forKey:BSSpeechTimerAppDelegateRestorationBundleVersionKey];
    }
    
    NSUserActivity* restorationActivity = [self.mainScreenSceneDelegate stateRestorationActivity];
    id<NSUserActivityDelegate> restorationActivityDelegate = [restorationActivity delegate];
    if (restorationActivityDelegate) {
        [restorationActivityDelegate userActivityWillSave:restorationActivity];
    }
    NSError* activityEncodeError = nil;
    NSData* userActivityInfoData;
    if (@available(iOS 11.0, *)) {
        userActivityInfoData = [NSKeyedArchiver archivedDataWithRootObject:restorationActivity.userInfo requiringSecureCoding:YES error:&activityEncodeError];
    } else {
        // Fallback on earlier versions
        userActivityInfoData = [NSKeyedArchiver archivedDataWithRootObject:restorationActivity.userInfo];
    }
    if (activityEncodeError) {
        DDLogError(@"Error encoding activity: %@", activityEncodeError);
    }
    if (userActivityInfoData) {
        [coder encodeObject:userActivityInfoData forKey:BSSpeechTimerAppDelegateRestorationMainSceneActivityUserInfoKey];
        [coder encodeObject:restorationActivity.activityType forKey:BSSpeechTimerAppDelegateRestorationMainSceneActivityTypeKey];
    }
    self.stateRestorationActivity = restorationActivity;
}

- (void)application:(UIApplication *)application didDecodeRestorableStateWithCoder:(NSCoder *)coder
{
    NSString* restorationActivityType = [coder decodeObjectOfClass:[NSString class] forKey:BSSpeechTimerAppDelegateRestorationMainSceneActivityTypeKey];
    if (restorationActivityType) {
        NSData* restorationActivityData = [coder decodeObjectOfClass:[NSData class] forKey:BSSpeechTimerAppDelegateRestorationMainSceneActivityUserInfoKey];
        if (restorationActivityData) {
            NSDictionary* userInfo;
            NSError* unarchiveError = nil;
            if (@available(iOS 11.0, *)) {
                /// see `[NSUserActivity userInfo]` for list of allowed classes.
                NSSet* allowedClasses = [NSSet setWithObjects:[NSArray class], [NSData class],[NSDate class], [NSDictionary class], [NSNull class], [NSNumber class], [NSSet class], [NSString class], [NSURL class], nil];
                userInfo = [NSKeyedUnarchiver unarchivedObjectOfClasses:allowedClasses fromData:restorationActivityData error:&unarchiveError];
            } else {
                userInfo = [NSKeyedUnarchiver unarchiveObjectWithData:restorationActivityData];
            }
            if (unarchiveError) {
                DDLogError(@"Error decoding restoration activity info: %@", unarchiveError);
            }
            if (userInfo) {
                NSUserActivity* restorationActivity = [[NSUserActivity alloc] initWithActivityType:restorationActivityType];
                [restorationActivity addUserInfoEntriesFromDictionary:userInfo];
                self.stateRestorationActivity = restorationActivity;
            }
        }
    }
}


//- (UIViewController *)application:(UIApplication *)application viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder
//{
//    DDLogDebug(@"restorationIdentifierPath: %@",identifierComponents);
//
//    NSString* restorationIdentifier = [identifierComponents lastObject];
//    if ([BSSpeechTimerViewControllerRestorationIdentifier isEqualToString:restorationIdentifier]) {
//        return self.speechTimerViewController;
//    } else if([BSSpeechHistoryListViewControllerRestorationIdentifier isEqualToString:restorationIdentifier]) {
//        return self.speechHistoryListViewController;
//    } else if([BSSpeechConfigViewControllerRestorationIdentifier isEqualToString:restorationIdentifier]) {
//        return self.speechConfigViewController;
//    } else if([BSSettingsViewControllerRestorationIdentifier isEqualToString:restorationIdentifier]) {
//        return self.settingsViewController;
//    } else if([BSMainTabBarController isEqualToString:restorationIdentifier]) {
//        return self.mainTabBarController;
//    } else if([BSSpeechHistoryNavigationControllerRestorationIdentifier isEqualToString:restorationIdentifier]) {
//        return self.speechHistoryNavigationController;
//    } else if([BSSpeechConfigNavigationControllerRestorationIdentifier isEqualToString:restorationIdentifier]) {
//        return self.speechConfigNavigationController;
//    } else if([BSSettingsNavigationControllerRestorationIdentifier isEqualToString:restorationIdentifier]) {
//        return self.settingsNavigationController;
//    }
//
//    return nil;
//}

    // MARK: UISceneSession Lifecycle

- (UISceneConfiguration *)application:(UIApplication *)application configurationForConnectingSceneSession:(UISceneSession *)connectingSceneSession options:(UISceneConnectionOptions *)options API_AVAILABLE(ios(13.0));
{
    // dataController may not be initialized on second run because the app delegate doesn't get called to set it up
    // This may not get called in the second run – iOS seems to just keep the scene configuration object.

    UISceneSessionRole sessionRole = connectingSceneSession.role;
    if([UIWindowSceneSessionRoleApplication isEqual:sessionRole]) {
        UISceneConfiguration* config = [[UISceneConfiguration alloc] initWithName:BSSpeechTimerMainScreenSceneConfiguration sessionRole:connectingSceneSession.role];
        config.delegateClass = [BSSpeechTimerMainScreenSceneDelegate class];
        return config;
    } else if([UIWindowSceneSessionRoleExternalDisplay isEqual:sessionRole]) {
        UISceneConfiguration* config = [[UISceneConfiguration alloc] initWithName:BSTimerDisplaySceneConfiguration sessionRole:connectingSceneSession.role];
        config.delegateClass = [BSTimerDisplaySceneDelegate class];
        return config;
    }
    return nil;
}

- (void)application:(UIApplication *)application didDiscardSceneSessions:(NSSet<UISceneSession *> *)sceneSessions API_AVAILABLE(ios(13.0));
{
    DDLogDebug(@"Discarded scene sessions: %@",sceneSessions);
}
@end
