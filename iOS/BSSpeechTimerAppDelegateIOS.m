//
//  BSAppDelegate.m
//  SpeechTimerHD
//
//  Created by Sasmito Adibowo on 20-06-13.
//
//
#import "FoundationAdditions.h"
#import "BSHumanInterfaceParameter+SpeechTimer.h"
#import "BSUserInterfaceDefaults.h"
#import "BSSpeechTimerAppDelegateIOS.h"
#import "BSSpeechTimerViewController_Phone.h"
#import "BSSpeechTimerViewController_Pad.h"
#import "BSSpeechHistoryListViewController_Phone.h"
#import "BSSpeechConfigViewController_Phone.h"
#import "BSSettingsViewController_Phone.h"
#import "BSSpeechHistoryLogic.h"
#import "BSSpeechTimerLogic.h"
#import "BSSpeechTimerMemento.h"
#import "BSSpeechTimerDocumentIOS.h"
#import "BSSpeechTimerAppDelegateLogic.h"
#import "BSSpeechTimerViewController_Ext.h"


NSString* const BSMainTabBarController = @"BSMainTabBarController";

@interface BSSpeechTimerAppDelegateIOS ()
@property (nonatomic) BOOL willRestoreApplicationState;
@property (nonatomic,strong) UIManagedDocument* document;
// hosts windows that are not in the primary screen.
@property (nonatomic,strong) NSMutableArray* externalWindows;
@end

@implementation BSSpeechTimerAppDelegateIOS



-(void) autoCreateDocumentWithCompletionHandler:(void(^)()) completionHandler
{
    NSFileManager* fileManager = [NSFileManager defaultManager];
    NSURL* documentsDir = [[fileManager URLsForDirectory:NSDocumentDirectory inDomains:NSUserDomainMask] lastObject];
    NSURL* documentFileName = [documentsDir URLByAppendingPathComponent:[BSSpeechTimerAppDelegateLogic defaultDocumentFileName]];
    BSSpeechTimerDocumentIOS* document = [[BSSpeechTimerDocumentIOS alloc] initWithFileURL:documentFileName];
    self.document = document;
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
    NSManagedObjectContext* managedObjectContext = self.document.managedObjectContext;
    UIViewController* rootViewController = nil;
    if (userInterfaceIdiom == UIUserInterfaceIdiomPad) {
        BSSpeechTimerViewController_Pad* ctrl = [BSSpeechTimerViewController_Pad new];
        rootViewController = ctrl;
    } else {
        // iPhone UI
        UIViewController* (^newTab)() = ^(UIViewController* rootCtrl,NSString* tabBarTitle) {
            UINavigationController* navCtrl = [[UINavigationController alloc] initWithRootViewController:rootCtrl];
            navCtrl.tabBarItem.title = tabBarTitle;
            rootCtrl.title = tabBarTitle;
            return navCtrl;
        };
        BSSpeechTimerViewController_Phone* timerCtrl = [BSSpeechTimerViewController_Phone new];
        timerCtrl.tabBarItem.title = NSLocalizedString(@"Timer", @"Tab Bar Item");
        
        BSSpeechHistoryListViewController_Phone* historyCtrl = [BSSpeechHistoryListViewController_Phone new];
        BSSpeechConfigViewController_Phone* configCtrl = [BSSpeechConfigViewController_Phone new];
        configCtrl.managedObjectContext = managedObjectContext;
        
        UITabBarController* tabBarController = [UITabBarController new];
        tabBarController.restorationIdentifier = BSMainTabBarController;
        tabBarController.viewControllers = @[
                                             timerCtrl,
                                             newTab(historyCtrl,NSLocalizedString(@"Speech History",@"Tab Bar Item")),
                                             newTab(configCtrl,NSLocalizedString(@"Speech Types",@"Tab Bar Item")),
                                             newTab([BSSettingsViewController_Phone new],NSLocalizedString(@"Settings",@"Tab Bar Item")),
                                             
                                             //[[UINavigationController alloc] initWithRootViewController:[BSSpeechConfigViewController_Phone new]]
                                             ];
        rootViewController = tabBarController;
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

#pragma mark UIApplicationDelegate

- (BOOL)application:(UIApplication *)application willFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
    self.window = [self newWindowForScreen:[UIScreen mainScreen]];
    [self autoCreateDocumentWithCompletionHandler:^{
        NSManagedObjectContext* managedObjectContext = self.document.managedObjectContext;
        [BSSpeechHistoryLogic defaultInstance].managedObjectContext = managedObjectContext;
        [BSSpeechTimerLogic defaultInstance].memento.managedObjectContext = managedObjectContext;
        [self setupUserInterface];
    }];
    return YES;
}


- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
    BSSpeechTimerLogic* timerLogic = [BSSpeechTimerLogic defaultInstance];
    if (!timerLogic.memento) {
        //setup a default one
        timerLogic.memento = [BSSpeechTimerMemento new];
    }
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
    BSSpeechTimerMemento* defaultSpeechTimerMemento = [BSSpeechTimerLogic defaultInstance].memento;
    if (defaultSpeechTimerMemento) {
        [coder encodeObject:defaultSpeechTimerMemento forKey:@"defaultSpeechTimerMemento"];
    }
    return YES;
}

- (BOOL)application:(UIApplication *)application shouldRestoreApplicationState:(NSCoder *)coder
{
    BSSpeechTimerMemento* defaultSpeechTimerMemento = [coder decodeObjectForKey:@"defaultSpeechTimerMemento"];
    if (defaultSpeechTimerMemento) {
        [BSSpeechTimerLogic defaultInstance].memento = defaultSpeechTimerMemento;
        self.willRestoreApplicationState = YES;
    }
    return self.willRestoreApplicationState;
}

- (void)application:(UIApplication *)application willEncodeRestorableStateWithCoder:(NSCoder *)coder
{

}

- (void)application:(UIApplication *)application didDecodeRestorableStateWithCoder:(NSCoder *)coder
{
    
}

- (UIViewController *)application:(UIApplication *)application viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder
{
    const UIUserInterfaceIdiom userInterfaceIdiom =[UIDevice currentDevice].userInterfaceIdiom;
    BSDebugLog(@"restorationIdentifierPath: %@",identifierComponents);
    /*
    NSString* restorationIdentifier = [identifierComponents lastObject];
    if ([BSMainTabBarController isEqualToString:restorationIdentifier]) {
        UITabBarController* ctrl = [UITabBarController new];
        ctrl.restorationIdentifier = BSMainTabBarController;
        self.window.rootViewController = ctrl;
        return ctrl;
    }*/
    return nil;
}
@end
