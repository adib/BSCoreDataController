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

#import "BSSpeechTimerViewController_Phone.h"
#import "BSSpeechTimerViewController_Pad.h"

#import "BSSpeechHistoryListViewController_Phone.h"
#import "BSSpeechHistoryListViewController_Pad.h"

#import "BSSpeechConfigViewController_Phone.h"
#import "BSSpeechConfigViewController_Pad.h"

#import "BSSettingsViewController_Phone.h"
#import "BSSettingsViewController_Pad.h"

#import "BSSpeechHistoryLogic.h"
#import "BSSpeechTimerLogic.h"
#import "BSSpeechConfigLogic.h"
#import "BSSpeechTimerMemento.h"
#import "BSSpeechTimerAppDelegateLogic.h"
#import "BSSpeechTimerViewController_Ext.h"
#import "BSSpeechTimerMotionHandler.h"
#import "BSSpeechTimerMainScreenWireframe.h"
#import "BSSpeechTimerMainScreenSceneDelegate.h"

NSString* const BSSpeechTimerFlurryAnalyticsID = @"35f99c46e2fe183637eef45e85176148";




@interface BSSpeechTimerAppDelegateIOS () <BSSpeechTimerViewControllerDelegate>
@property (nonatomic,strong) UIManagedDocument* document;
// hosts windows that are not in the primary screen.
@property (nonatomic,strong) NSMutableArray* externalWindows;

@property (nonatomic,strong,readonly) BSSpeechTimerViewControllerIOS* speechTimerViewController;
@property (nonatomic,strong,readonly) BSSpeechHistoryListViewControllerIOS* speechHistoryListViewController;
@property (nonatomic,strong,readonly) BSSpeechConfigViewControllerIOS* speechConfigViewController;
@property (nonatomic,strong,readonly) BSSettingsViewControllerIOS* settingsViewController;

@property (nonatomic,strong,readonly) UITabBarController* mainTabBarController;
@property (nonatomic,strong,readonly) UINavigationController* speechHistoryNavigationController;
@property (nonatomic,strong,readonly) UINavigationController* speechConfigNavigationController;
@property (nonatomic,strong,readonly) UINavigationController* settingsNavigationController;

@property (nonatomic) BOOL applicationWantsToCrash;


@property (nonatomic, strong, readonly) BSSpeechTimerDataController* speechTimerDataController;
@end

@implementation BSSpeechTimerAppDelegateIOS {
}


-(void) setupUserInterface
{    
    const UIUserInterfaceIdiom userInterfaceIdiom =[UIDevice currentDevice].userInterfaceIdiom;
    UIViewController* rootViewController = nil;
    if (userInterfaceIdiom == UIUserInterfaceIdiomPad) {
        BSSpeechTimerViewControllerIOS* ctrl = self.speechTimerViewController;
        rootViewController = ctrl;
    } else {
        rootViewController = self.mainTabBarController;
    }
    self.window.rootViewController = rootViewController;
    [self setupScreenConnectionNotificationHandlers];
    
    [[UIScreen screens] enumerateObjectsUsingBlock:^(UIScreen* screen, NSUInteger idx, BOOL *stop) {
        if (idx > 0) {
            // skip the main screen at index 0
            [self setupExternalWindowForScreen:screen];
        }
    }];

    [self.window makeKeyAndVisible];
}

- (void)setupScreenConnectionNotificationHandlers
{
    NSNotificationCenter* center = [NSNotificationCenter defaultCenter];
    
    [center addObserver:self selector:@selector(handleScreenConnectNotification:)
                   name:UIScreenDidConnectNotification object:nil];
    [center addObserver:self selector:@selector(handleScreenDisconnectNotification:)
                   name:UIScreenDidDisconnectNotification object:nil];
}


-(BOOL) setupExternalWindowForScreen:(UIScreen*) newScreen
{
    NSMutableArray* externalWindows = self.externalWindows;
    for (UIWindow* existingWindow in externalWindows) {
        if (existingWindow.screen == newScreen) {
            existingWindow.hidden = NO;
            return NO;
        }
    }
    BSSpeechTimerLogic* timerLogic = _speechTimerDataController.speechTimerLogic;
    newScreen.overscanCompensation = UIScreenOverscanCompensationInsetBounds;
    UIWindow* secondWindow = [self newWindowForScreen:newScreen];
    BSSpeechTimerViewController_Ext* ctrl = [BSSpeechTimerViewController_Ext new];
    // TODO: test this
    ctrl.delegate = self;
    ctrl.speechTimerLogic = timerLogic;
    secondWindow.rootViewController = ctrl;
    
    [externalWindows addObject:secondWindow];
    secondWindow.hidden = NO;
    return YES;
}

#pragma mark Factories

-(UIWindow*) newWindowForScreen:(UIScreen*) screen
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    
    UIWindow* window = [[UIWindow alloc] initWithFrame:[screen bounds]];
    window.screen = screen;
    window.backgroundColor = params[@"defaultBackgroundColor"];
    window.opaque = YES;

    // Override point for customization after application launch.
    window.tintColor = params[@"tintColor"];
    return window;
}


#pragma mark Notification Handlers

- (void)handleScreenConnectNotification:(NSNotification*)aNotification
{
    UIScreen*    newScreen = [aNotification object];
    [self setupExternalWindowForScreen:newScreen];
}


- (void)handleScreenDisconnectNotification:(NSNotification*)aNotification
{
    UIScreen* disconnectedScreen = [aNotification object];
    NSMutableArray* externalWindows = self.externalWindows;
    NSMutableArray* removingWindows = [NSMutableArray arrayWithCapacity:externalWindows.count];
    for (UIWindow* window in externalWindows) {
        if (window.screen == disconnectedScreen) {
            window.hidden = YES;
            [removingWindows addObject:window];
        }
    }
    
    [externalWindows removeObjectsInArray:removingWindows];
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

@synthesize speechTimerViewController = _speechTimerViewController;

-(BSSpeechTimerViewControllerIOS *)speechTimerViewController
{
    if (!_speechTimerViewController) {
        switch ([UIDevice currentDevice].userInterfaceIdiom) {
            case UIUserInterfaceIdiomPad:
                _speechTimerViewController = [BSSpeechTimerViewController_Pad new];
                break;
            default:
                _speechTimerViewController = [BSSpeechTimerViewController_Phone new];
                _speechTimerViewController.tabBarItem.title = NSLocalizedString(@"Timer", @"Tab Bar Item");
                _speechTimerViewController.tabBarItem.image = [UIImage imageNamed:@"BSTimerTabBarIcon"];
                _speechTimerViewController.tabBarItem.selectedImage = [UIImage imageNamed:@"BSTimerSelectedTabBarIcon"];
                break;
        }
        
        _speechTimerViewController.restorationIdentifier = BSSpeechTimerViewControllerRestorationIdentifier;
        _speechTimerViewController.delegate = self;
    }
    return _speechTimerViewController;
}

@synthesize speechHistoryListViewController = _speechHistoryListViewController;

-(BSSpeechHistoryListViewControllerIOS *)speechHistoryListViewController
{
    if (!_speechHistoryListViewController) {
        switch ([UIDevice currentDevice].userInterfaceIdiom) {
            case UIUserInterfaceIdiomPad:
                _speechHistoryListViewController = [BSSpeechHistoryListViewController_Pad new];
                break;
            default:
                _speechHistoryListViewController = [BSSpeechHistoryListViewController_Phone new];
                _speechHistoryListViewController.tabBarItem = [[UITabBarItem alloc] initWithTabBarSystemItem:UITabBarSystemItemHistory tag:0];
                break;
        }
        _speechHistoryListViewController.title = NSLocalizedString(@"Speech History",@"Tab Bar Item");
        _speechHistoryListViewController.restorationIdentifier = BSSpeechHistoryListViewControllerRestorationIdentifier;
        _speechHistoryListViewController.speechHistoryLogic = _speechTimerDataController.speechHistoryLogic;
    }
    return _speechHistoryListViewController;
}


@synthesize speechConfigViewController = _speechConfigViewController;

-(BSSpeechConfigViewControllerIOS *)speechConfigViewController
{
    if (!_speechConfigViewController) {
        switch ([UIDevice currentDevice].userInterfaceIdiom) {
            case UIUserInterfaceIdiomPad:
                _speechConfigViewController = [BSSpeechConfigViewController_Pad new];
                break;
            default:
                _speechConfigViewController = [BSSpeechConfigViewController_Phone new];
                _speechConfigViewController.tabBarItem.image = [UIImage imageNamed:@"BSSpeechTypesTabBarIcon"];
                _speechConfigViewController.tabBarItem.selectedImage = [UIImage imageNamed:@"BSSpeechTypesSelectedTabBarIcon"];
                break;
        }
        _speechConfigViewController.title = NSLocalizedString(@"Speech Types",@"Tab Bar Item");
        _speechConfigViewController.restorationIdentifier = BSSpeechConfigViewControllerRestorationIdentifier;
        _speechConfigViewController.speechConfigLogic = _speechTimerDataController.speechConfigLogic;
    }
    return _speechConfigViewController;
}


@synthesize settingsViewController = _settingsViewController;

-(BSSettingsViewControllerIOS *)settingsViewController
{
    if (!_settingsViewController) {
        switch ([UIDevice currentDevice].userInterfaceIdiom) {
            case UIUserInterfaceIdiomPad:
                _settingsViewController = [BSSettingsViewController_Pad new];
                break;
            default:
                _settingsViewController = [BSSettingsViewController_Phone new];
                _settingsViewController.tabBarItem.image = [UIImage imageNamed:@"BSSettingsTabBarIcon"];
                _settingsViewController.tabBarItem.selectedImage = [UIImage imageNamed:@"BSSettingsSelectedTabBarIcon"];
                break;
        }
        _settingsViewController.title = NSLocalizedString(@"Settings",@"Tab Bar Item");
        _settingsViewController.restorationIdentifier = BSSettingsViewControllerRestorationIdentifier;
    }
    return _settingsViewController;
}


@synthesize mainTabBarController = _mainTabBarController;

-(UITabBarController *)mainTabBarController
{
    if (!_mainTabBarController) {
        UITabBarController* tabBarController = [UITabBarController new];
        tabBarController.restorationIdentifier = BSMainTabBarController;
        tabBarController.viewControllers = @[
                                             self.speechTimerViewController,
                                             self.speechHistoryNavigationController,
                                             self.speechConfigNavigationController,
                                             self.settingsNavigationController
                                             ];
        _mainTabBarController = tabBarController;
    }
    return _mainTabBarController;
}

@synthesize speechHistoryNavigationController = _speechHistoryNavigationController;

-(UINavigationController *)speechHistoryNavigationController
{
    if (!_speechHistoryNavigationController) {
        _speechHistoryNavigationController = [[UINavigationController alloc] initWithRootViewController:self.speechHistoryListViewController];
        _speechHistoryNavigationController.tabBarItem.title = self.speechHistoryListViewController.title;
        _speechHistoryNavigationController.restorationIdentifier = BSSpeechHistoryNavigationControllerRestorationIdentifier;
    }
    return _speechHistoryNavigationController;
}

@synthesize speechConfigNavigationController = _speechConfigNavigationController;

-(UINavigationController *)speechConfigNavigationController
{
    if (!_speechConfigNavigationController) {
        _speechConfigNavigationController = [[UINavigationController alloc] initWithRootViewController:self.speechConfigViewController];
        _speechConfigNavigationController.tabBarItem.title = self.speechConfigViewController.title;
        _speechConfigNavigationController.restorationIdentifier = BSSpeechConfigNavigationControllerRestorationIdentifier;
    }
    return _speechConfigNavigationController;
}

@synthesize settingsNavigationController = _settingsNavigationController;

-(UINavigationController *)settingsNavigationController
{
    if (!_settingsNavigationController) {
        _settingsNavigationController = [[UINavigationController alloc] initWithRootViewController:self.settingsViewController];
        _settingsNavigationController.tabBarItem.title = self.settingsViewController.title;
        _settingsNavigationController.restorationIdentifier = BSSettingsNavigationControllerRestorationIdentifier;
    }
    return _settingsNavigationController;
}


@synthesize speechTimerDataController = _speechTimerDataController;

-(BSSpeechTimerDataController *)speechTimerDataController {
    if (!_speechTimerDataController) {
        _speechTimerDataController = [BSSpeechTimerDataController new];
    }
    return _speechTimerDataController;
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
    
    
    // There have been instances that the iCloud container is not ready yet and returns nil on configurePersistentCoordinator without reporting an error.
    // Hence we need to just re-try opening the data file a few times.
    int __block dataOpenTryCount = 3;
    void __block (^dataControllerOpenCompletionBlock)(BOOL) = nil;
    void (^dataControllerOpenCompletionHandler)(BOOL) = ^(BOOL success) {
        if (success) {
            dataControllerOpenCompletionBlock = nil;

            NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
            [nc addObserver:self selector:@selector(handleShouldSave:) name:BSSpeechTimerShouldSaveNotification object:nil];
            
            BSSpeechConfigLogic* speechConfigLogic = ctrl.speechConfigLogic;
            [speechConfigLogic setupSpeechTypes];
            [speechConfigLogic cleanupSpeechTypes];
            
            if (!poseForLaunchImage) {
                [ctrl.speechTimerLogic wakeUp];
            }
            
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
    
    
//    self.window = [self newWindowForScreen:[UIScreen mainScreen]];
//    [self setupUserInterface];
//    if (poseForLaunchImage) {
//        UIViewController* mainCtrl = self.window.rootViewController;
//        if ([mainCtrl isKindOfClass:[UITabBarController class]]) {
//            UITabBarController* tabCtrl = (id) mainCtrl;
//            for(UITabBarItem* barItem in tabCtrl.tabBar.items) {
//                barItem.title = @"";
//            }
//        }
//    }
    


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
}

- (void)applicationDidEnterBackground:(UIApplication *)application
{
    // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later. 
    // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
}

- (void)applicationWillEnterForeground:(UIApplication *)application
{
    // Called as part of the transition from the background to the inactive state; here you can undo many of the changes made on entering the background.
}

- (void)applicationDidBecomeActive:(UIApplication *)application
{
    // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
}

- (void)applicationWillTerminate:(UIApplication *)application
{
    // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
}

- (BOOL)application:(UIApplication *)application shouldSaveApplicationState:(NSCoder *)coder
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
    } else if([[coder decodeObjectForKey:@"userInterfaceIdiom"] intValue] != (int)[[UIDevice currentDevice] userInterfaceIdiom]) {
        // The iOS simulator allows switching UI idioms, so prevent UI restore if the idiom changes otherwise the UI controller classes aren't restored properly.
        return NO;
    }
    
    // check if the bundle IDs differ. if it is, don't restore state.
    NSBundle* mainBundle = [NSBundle mainBundle];
    NSString* bundleVersion = [mainBundle objectForInfoDictionaryKey:(__bridge id)kCFBundleVersionKey];
    NSString* savedBundleVersion = [coder decodeObjectForKey:BSAppBuildNumberRestorationKey];
    BOOL shouldRestore = [bundleVersion isEqual:savedBundleVersion];
    if (shouldRestore) {
        //_mainTabBarController = [coder decodeObjectForKey:@"mainTabBarController"];
    }
    
    return shouldRestore;
}

- (void)application:(UIApplication *)application willEncodeRestorableStateWithCoder:(NSCoder *)coder
{
    NSBundle* mainBundle = [NSBundle mainBundle];
    NSString* bundleVersion = [mainBundle objectForInfoDictionaryKey:(__bridge id)kCFBundleVersionKey];
    if (bundleVersion) {
        [coder encodeObject:bundleVersion forKey:BSAppBuildNumberRestorationKey];
    }
    // don't save/restore speechTimerDataController since the app folder may be different on next launch.
    
    [coder encodeObject:@([[UIDevice currentDevice] userInterfaceIdiom]) forKey:@"userInterfaceIdiom"];
}

- (void)application:(UIApplication *)application didDecodeRestorableStateWithCoder:(NSCoder *)coder
{
    
}


- (UIViewController *)application:(UIApplication *)application viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder
{
    DDLogDebug(@"restorationIdentifierPath: %@",identifierComponents);
    
    NSString* restorationIdentifier = [identifierComponents lastObject];
    if ([BSSpeechTimerViewControllerRestorationIdentifier isEqualToString:restorationIdentifier]) {
        return self.speechTimerViewController;
    } else if([BSSpeechHistoryListViewControllerRestorationIdentifier isEqualToString:restorationIdentifier]) {
        return self.speechHistoryListViewController;
    } else if([BSSpeechConfigViewControllerRestorationIdentifier isEqualToString:restorationIdentifier]) {
        return self.speechConfigViewController;
    } else if([BSSettingsViewControllerRestorationIdentifier isEqualToString:restorationIdentifier]) {
        return self.settingsViewController;
    } else if([BSMainTabBarController isEqualToString:restorationIdentifier]) {
        return self.mainTabBarController;
    } else if([BSSpeechHistoryNavigationControllerRestorationIdentifier isEqualToString:restorationIdentifier]) {
        return self.speechHistoryNavigationController;
    } else if([BSSpeechConfigNavigationControllerRestorationIdentifier isEqualToString:restorationIdentifier]) {
        return self.speechConfigNavigationController;
    } else if([BSSettingsNavigationControllerRestorationIdentifier isEqualToString:restorationIdentifier]) {
        return self.settingsNavigationController;
    }
    
    return nil;
}

    // MARK: UISceneSession Lifecycle

- (UISceneConfiguration *)application:(UIApplication *)application configurationForConnectingSceneSession:(UISceneSession *)connectingSceneSession options:(UISceneConnectionOptions *)options API_AVAILABLE(ios(13.0));
{
    UISceneSessionRole sessionRole = connectingSceneSession.role;
    if([UIWindowSceneSessionRoleApplication isEqual:sessionRole]) {
        UISceneConfiguration* config = [[UISceneConfiguration alloc] initWithName:@"Default Configuration" sessionRole:connectingSceneSession.role];
        config.delegateClass = [BSSpeechTimerMainScreenSceneDelegate class];
        
        NSDictionary* userInfo = connectingSceneSession.userInfo;
        NSMutableDictionary* sessionInfo = userInfo != nil ? [NSMutableDictionary dictionaryWithDictionary:userInfo] : [NSMutableDictionary new];
        [sessionInfo setObject:self.speechTimerDataController forKey:BSSpeechTimerSceneDataController];
        connectingSceneSession.userInfo = sessionInfo;
        return config;
    } else if([UIWindowSceneSessionRoleExternalDisplay isEqual:sessionRole]) {
        // TODO: handle external display scene
    }
    return nil;
}

- (void)application:(UIApplication *)application didDiscardSceneSessions:(NSSet<UISceneSession *> *)sceneSessions;
{
    DDLogDebug(@"Discarded scene sessions: %@",sceneSessions);
}
@end
