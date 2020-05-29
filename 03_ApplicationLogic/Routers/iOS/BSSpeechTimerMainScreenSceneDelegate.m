//
//  BSSpeechTimerMainScreenSceneDelegate.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 23/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import "BSSpeechTimerMainScreenSceneDelegate.h"
#import "BSSpeechTimerMainScreenWireframe.h"

#import "BSSpeechTimerDataController.h"
#import "BSUserInterfaceDefaults.h"

#import "SpeechTimerConstants.h"

@interface BSSpeechTimerMainScreenSceneDelegate()<BSSpeechTimerMainScreenWireframeDelegate>

-(void) didBecomeActive;
-(void) willResignActive;

-(void) didEnterBackground;
-(void) willEnterForeground;

@property (nonatomic, strong, nullable) UIWindow* window;

@property (nonatomic, strong, null_resettable) BSSpeechTimerMainScreenWireframe* wireframe;

@property (nonatomic, strong, nullable) UISceneSession* sceneSession API_AVAILABLE(ios(13.0));

@property (nonatomic) BOOL isBackground;

@end


BSSpeechTimerDataController* BSSpeechTimerMainScreenSceneDelegate_dataController = nil;

@implementation BSSpeechTimerMainScreenSceneDelegate

-(instancetype)init
{
    if (self = [super init]) {
        if (@available(iOS 13.0, *)) {
            // nothing
        } else {
            // setup UIApplication notifications since the scene delegate methods won't get called
            NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
            [nc addObserver:self selector:@selector(applicationWillResignActive:) name:UIApplicationWillResignActiveNotification object:nil];
            [nc addObserver:self selector:@selector(applicationDidBecomeActive:) name:UIApplicationDidBecomeActiveNotification object:nil];
            [nc addObserver:self selector:@selector(applicationWillEnterForeground:) name:UIApplicationWillEnterForegroundNotification object:nil];
            [nc addObserver:self selector:@selector(applicationDidEnterBackground:) name:UIApplicationDidEnterBackgroundNotification object:nil];
        }

    }
    return self;
}

-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

-(void) configureWindowWithSessionRestorationActivity:(NSUserActivity* _Nullable) activity
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    UIWindow* window = self.window;
    window.backgroundColor = params[@"defaultBackgroundColor"];
    window.opaque = YES;
    window.tintColor = params[@"tintColor"];
    
    window.rootViewController = [self.wireframe newInitialViewControllerWithStateRestorationActivity:activity];
}


-(NSUserActivity *)stateRestorationActivity
{
    return self.wireframe.userActivity;
}


-(void) didBecomeActive;
{
    [self.wireframe didBecomeActive];
}


-(void) willResignActive;
{
    [self.wireframe willResignActive];
}


-(void) didEnterBackground;
{
    [self.wireframe didEnterBackground];
    [[NSNotificationQueue defaultQueue] enqueueNotification:[NSNotification notificationWithName:BSSpeechTimerShouldSaveNotification object:self] postingStyle:NSPostASAP];
}

-(void) willEnterForeground;
{
    [self.wireframe willEnterForeground];
}


// MARK: - Properties

@synthesize window = _window;

@synthesize wireframe = _wireframe;

-(BSSpeechTimerMainScreenWireframe *)wireframe
{
    if (!_wireframe) {
        BSSpeechTimerDataController* dataController = [[self class] dataController];
        _wireframe = [[BSSpeechTimerMainScreenWireframe alloc] initWithDataController:dataController];
        _wireframe.delegate = self;
    }
    return _wireframe;
}


+(void)setDataController:(BSSpeechTimerDataController *)dataController
{
    BSSpeechTimerMainScreenSceneDelegate_dataController = dataController;
}


+(BSSpeechTimerDataController*) dataController
{
    return BSSpeechTimerMainScreenSceneDelegate_dataController;
}

// TODO: UI Restoration?



// MARK: - BSBackwardCompatibleSceneDelegate

-(void) setupWindowForScreen:(UIScreen*) screen stateRestorationActivity:(NSUserActivity* _Nullable) userActivity;
{
    CGRect screenBounds = [screen bounds];
    UIWindow* window = [[UIWindow alloc] initWithFrame:screenBounds];
    window.screen = screen;
    self.window = window;
    [self configureWindowWithSessionRestorationActivity:userActivity];
    [window makeKeyAndVisible];
}


-(void) cleanupWindow
{
    self.window = nil;
}

// MARK: - Notification Handlers

// MARK: Application Event Notifications - only for iOS 12 or less



- (void)applicationWillResignActive:(NSNotification *)notification
{
    // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
    // Use this method to pause ongoing tasks, disable timers, and throttle down OpenGL ES frame rates. Games should use this method to pause the game.
    DDLogDebug(@"Will resign active");
    [self willResignActive];
}

- (void)applicationDidEnterBackground:(NSNotification *)notification
{
    // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
    // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
    DDLogDebug(@"Did Enter Background");
    [self didEnterBackground];

}

- (void)applicationWillEnterForeground:(NSNotification *)notification
{
    // Called as part of the transition from the background to the inactive state; here you can undo many of the changes made on entering the background.
    [self willEnterForeground];
}

- (void)applicationDidBecomeActive:(NSNotification *)notification
{
    // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
     DDLogDebug(@"Did Become Active");
    [self didBecomeActive];
}


// MARK: - BSSpeechTimerMainScreenWireframeDelegate

-(void)wireframeRequestSceneRefresh:(BSSpeechTimerMainScreenWireframe *)wireframe
{
    if (@available(iOS 13.0, *)) {
        UISceneSession* session = self.sceneSession;
        if (session && self.isBackground) {
            [[UIApplication sharedApplication] requestSceneSessionRefresh:session];
        }
    } else {
        // Fallback on earlier versions
    }
}
// MARK: - UISceneDelegate

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions API_AVAILABLE(ios(13.0));
{
    if([scene isKindOfClass:[UIWindowScene class]]) {
        UIWindowScene* windowScene = (UIWindowScene*) scene;
        UIWindow* window = [[UIWindow alloc] initWithWindowScene:windowScene];
        self.window = window;
        NSString* sessionIdentifier = session.persistentIdentifier;
        NSUserActivity* restorationActivity = nil;
        for (NSUserActivity* activity in connectionOptions.userActivities) {
            if ([[BSSpeechTimerMainScreenWireframe activityType] isEqual:activity.activityType]) {
                restorationActivity = activity;
                break;
            }
        }
        if (!restorationActivity) {
            restorationActivity = session.stateRestorationActivity;
        }
        DDLogDebug(@"Window Scene did connect with ID: %@ - delegate %@", sessionIdentifier, self);
        [self configureWindowWithSessionRestorationActivity:session.stateRestorationActivity];
        [window makeKeyAndVisible];
    }
    self.sceneSession = session;
}

- (void)sceneDidDisconnect:(UIScene *)scene API_AVAILABLE(ios(13.0));
{
    if([scene isKindOfClass:[UIWindowScene class]]) {
        DDLogDebug(@"Window Scene did dis-connect delegate %@", self);

        [self cleanupWindow];
    }
    self.sceneSession = nil;
}

- (NSUserActivity *)stateRestorationActivityForScene:(UIScene *)scene API_AVAILABLE(ios(13.0));
{
    return [self stateRestorationActivity];
}
// TODO: autosave on backgrounding.

-(void)sceneWillResignActive:(UIScene *)scene API_AVAILABLE(ios(13.0));
{
    DDLogDebug(@"Will Resign Active");
    [self willResignActive];
    UISceneActivationConditions* activationConditions = [self.wireframe newSceneActivationConditions];
    if (activationConditions) {
        scene.activationConditions = activationConditions;
    }
}

-(void)sceneDidBecomeActive:(UIScene *)scene API_AVAILABLE(ios(13.0))
{
    [self didBecomeActive];
}

-(void)sceneDidEnterBackground:(UIScene *)scene API_AVAILABLE(ios(13.0))
{
    [self didEnterBackground];
    UISceneActivationConditions* activationConditions = [self.wireframe newSceneActivationConditions];
    if (activationConditions) {
        scene.activationConditions = activationConditions;
    }
}

-(void)sceneWillEnterForeground:(UIScene *)scene API_AVAILABLE(ios(13.0))
{
    [self willEnterForeground];
    self.isBackground = NO;
}

@end


NSString* const BSSpeechTimerMainScreenSceneConfiguration = @"com.basilsalad.speechtimer.scene.default";

