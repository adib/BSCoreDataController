//
//  BSAppDelegate.m
//  SpeechTimerHD
//
//  Created by Sasmito Adibowo on 20-06-13.
//
//
#import "FoundationAdditions.h"
#import "BSHumanInterfaceParameter+SpeechTimer.h"
#import "BSHumanInterfaceParameter.h"
#import "BSSpeechTimerAppDelegateIOS.h"
#import "BSSpeechTimerViewController_Phone.h"
#import "BSSpeechTimerViewController_Pad.h"
#import "BSSpeechHistoryListViewController_Phone.h"
#import "BSSpeechConfigViewController_Phone.h"
#import "BSSettingsViewController_Phone.h"
#import "BSSpeechHistoryLogic.h"

#import "BSSpeechTimerDocumentIOS.h"
#import "BSSpeechTimerAppDelegateLogic.h"

@interface BSSpeechTimerAppDelegateIOS ()
@property (nonatomic,strong) UIManagedDocument* document;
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


#pragma mark UIApplicationDelegate

- (BOOL)application:(UIApplication *)application willFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
    BSHumanInterfaceParameter* params = [BSHumanInterfaceParameter defaultInstance];
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    // Override point for customization after application launch.
    self.window.backgroundColor = params[@"defaultBackgroundColor"];
    //self.window.opaque = NO;
    self.window.tintColor = params[@"tintColor"];
    const UIUserInterfaceIdiom userInterfaceIdiom =[UIDevice currentDevice].userInterfaceIdiom;
    [self autoCreateDocumentWithCompletionHandler:^{
        NSManagedObjectContext* managedObjectContext = self.document.managedObjectContext;
        UIViewController* rootViewController = nil;
        [BSSpeechHistoryLogic defaultInstance].managedObjectContext = managedObjectContext;
        if (userInterfaceIdiom == UIUserInterfaceIdiomPad) {
            BSSpeechTimerViewController_Pad* ctrl = [BSSpeechTimerViewController_Pad new];
            ctrl.managedObjectContext = managedObjectContext;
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
        [self.window makeKeyAndVisible];
    }];
    return YES;
}


- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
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

@end
