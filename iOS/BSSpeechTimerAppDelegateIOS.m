//
//  BSAppDelegate.m
//  SpeechTimerHD
//
//  Created by Sasmito Adibowo on 20-06-13.
//
//
#import "FoundationAdditions.h"
#import "SpeechTimerConstants.h"
#import "BSUserInterfaceDefaults.h"
#import "BSSpeechTimerAppDelegateIOS.h"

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
#import "BSSpeechTimerDocument.h"
#import "BSSpeechTimerAppDelegateLogic.h"
#import "BSSpeechTimerViewController_Ext.h"

NSString* const BSSpeechTimerViewControllerRestorationIdentifier = @"BSSpeechTimerViewControllerRestorationIdentifier";
NSString* const BSSpeechHistoryListViewControllerRestorationIdentifier = @"BSSpeechHistoryListViewControllerRestorationIdentifier";
NSString* const BSSpeechConfigViewControllerRestorationIdentifier = @"BSSpeechConfigViewControllerRestorationIdentifier";
NSString* const BSSettingsViewControllerRestorationIdentifier = @"BSSettingsViewControllerRestorationIdentifier";

NSString* const BSSpeechHistoryNavigationControllerRestorationIdentifier = @"BSSpeechHistoryNavigationControllerRestorationIdentifier";
NSString* const BSSpeechConfigNavigationControllerRestorationIdentifier = @"BSSpeechConfigNavigationControllerRestorationIdentifier";
NSString* const BSSettingsNavigationControllerRestorationIdentifier = @"BSSettingsNavigationControllerRestorationIdentifier";

NSString* const BSMainTabBarController = @"BSMainTabBarController";

@interface BSSpeechTimerAppDelegateIOS () <BSSpeechTimerViewControllerDelegate>
@property (nonatomic) BOOL restoringApplicationState;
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

@end

@implementation BSSpeechTimerAppDelegateIOS



-(void) autoCreateDocumentWithCompletionHandler:(void(^)()) completionHandler
{
    NSFileManager* fileManager = [NSFileManager defaultManager];
    NSURL* documentsDir = [[fileManager URLsForDirectory:NSDocumentDirectory inDomains:NSUserDomainMask] lastObject];
    NSURL* documentFileName = [documentsDir URLByAppendingPathComponent:[BSSpeechTimerDocument defaultFileName]];
    BSSpeechTimerDocument* document = [[BSSpeechTimerDocument alloc] initWithFileURL:documentFileName];
    self.document = document;
    
    NSDictionary* storeOptions = @{
        NSPersistentStoreUbiquitousContainerIdentifierKey: BSSpeechTimerDocumentCommonUbiquityContainerIdentifier,
        NSPersistentStoreUbiquitousContentURLKey: @"AutoCreated",
        NSPersistentStoreUbiquitousContentNameKey : @"Default"
        };
    document.persistentStoreOptions = storeOptions;
    
    if ([fileManager fileExistsAtPath:[documentFileName path]]) {
        [document openWithCompletionHandler:^(BOOL success) {
            BSDebugLog(@"Open success: %d",success);
            if (completionHandler) {
                completionHandler();
            }
        }];
    } else {
        [document prepopulate];
        [document saveToURL:documentFileName forSaveOperation:UIDocumentSaveForCreating completionHandler:^(BOOL success) {
            BSDebugLog(@"Save success: %d",success);
            if (completionHandler) {
                completionHandler();
            }
        }];
    }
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
    
    UIWindow* secondWindow = [self newWindowForScreen:newScreen];
    UIViewController* ctrl = [BSSpeechTimerViewController_Ext new];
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
        _speechTimerViewController.speechTimerLogic = [BSSpeechTimerLogic defaultInstance];
        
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
        _speechHistoryListViewController.speechHistoryLogic = [BSSpeechHistoryLogic defaultInstance];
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
        _speechConfigViewController.speechConfigLogic = [BSSpeechConfigLogic defaultInstance];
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


#pragma mark UIApplicationDelegate

- (BOOL)application:(UIApplication *)application willFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
    [UIApplication registerObjectForStateRestoration:[BSSpeechTimerLogic defaultInstance] restorationIdentifier:@"defaultSpeechTimerLogic"];
    [UIApplication registerObjectForStateRestoration:[BSSpeechHistoryLogic defaultInstance] restorationIdentifier:@"defaultSpeechHistoryLogic"];
    [UIApplication registerObjectForStateRestoration:[BSSpeechConfigLogic defaultInstance] restorationIdentifier:@"defaultSpeechConfigLogic"];
    self.window = [self newWindowForScreen:[UIScreen mainScreen]];
    [self autoCreateDocumentWithCompletionHandler:^{
        UIManagedDocument* document = self.document;
        NSManagedObjectContext* managedObjectContext = document.managedObjectContext;
        [BSSpeechHistoryLogic defaultInstance].managedObjectContext = managedObjectContext;
        [BSSpeechTimerLogic defaultInstance].managedObjectContext = managedObjectContext;
        [BSSpeechConfigLogic defaultInstance].managedObjectContext = managedObjectContext;
        [[NSNotificationCenter defaultCenter] postNotificationName:BSSpeechTimerDocumentAvailableNotification object:document];
    }];
    [self setupUserInterface];
    return YES;
}


- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
    BSSpeechTimerLogic* timerLogic = [BSSpeechTimerLogic defaultInstance];
    [timerLogic refreshDisplays];
    return YES;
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
    //[[BSSpeechTimerLogic defaultInstance] encodeRestorableStateWithCoder:coder];
    return YES;
}

- (BOOL)application:(UIApplication *)application shouldRestoreApplicationState:(NSCoder *)coder
{
    // [[BSSpeechTimerLogic defaultInstance] decodeRestorableStateWithCoder:coder];
    self.restoringApplicationState = YES;
    return self.restoringApplicationState;
}

- (void)application:(UIApplication *)application willEncodeRestorableStateWithCoder:(NSCoder *)coder
{

}

- (void)application:(UIApplication *)application didDecodeRestorableStateWithCoder:(NSCoder *)coder
{
    
}


- (UIViewController *)application:(UIApplication *)application viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder
{
    BSDebugLog(@"restorationIdentifierPath: %@",identifierComponents);
    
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
    
    Class cls = NSClassFromString(restorationIdentifier);
    if ([cls isSubclassOfClass:[UIViewController class]]) {
        return [cls new];
    }
        
    return nil;
}
@end
