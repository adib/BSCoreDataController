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

@interface BSSpeechTimerMainScreenSceneDelegate()

@property (nonatomic, strong, nullable) UIWindow* window;

@property (nonatomic, strong, nullable) BSSpeechTimerMainScreenWireframe* wireframe;




@end


BSSpeechTimerDataController* BSSpeechTimerMainScreenSceneDelegate_dataController = nil;

@implementation BSSpeechTimerMainScreenSceneDelegate

-(void) configureWindowWithSessionIdentifier:(NSString*) sessionIdentifier restorationActivity:(NSUserActivity* _Nullable) activity
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    UIWindow* window = self.window;
    window.backgroundColor = params[@"defaultBackgroundColor"];
    window.opaque = YES;
    window.tintColor = params[@"tintColor"];
    
    BSSpeechTimerDataController* dataController = [[self class] dataController];
    BSSpeechTimerMainScreenWireframe* wireframe = self.wireframe;
    if (!wireframe || ![sessionIdentifier isEqual:wireframe.sessionIdentifier]) {
        wireframe = [[BSSpeechTimerMainScreenWireframe alloc] initWithSessionIdentifier:sessionIdentifier dataController:dataController];
    }
    window.rootViewController = [wireframe newInitialViewControllerWithStateRestorationActivity:activity];
    self.wireframe = wireframe;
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
}

-(void) willEnterForeground;
{
    [self.wireframe willEnterForeground];
}


// MARK: - Properties

@synthesize window = _window;

@synthesize wireframe = _wireframe;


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

-(void) setupWindowForScreen:(UIScreen*) screen;
{
    CGRect screenBounds = [screen bounds];
    UIWindow* window = [[UIWindow alloc] initWithFrame:screenBounds];
    window.screen = screen;
    self.window = window;
    NSString* sessionIdentifier = [[NSUUID UUID] UUIDString];
    [self configureWindowWithSessionIdentifier:sessionIdentifier restorationActivity:nil];
    [window makeKeyAndVisible];
}


-(void) cleanupWindow
{
    self.window = nil;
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
        [self configureWindowWithSessionIdentifier:sessionIdentifier  restorationActivity:session.stateRestorationActivity];
        [window makeKeyAndVisible];
    }
}

- (void)sceneDidDisconnect:(UIScene *)scene API_AVAILABLE(ios(13.0));
{
    if([scene isKindOfClass:[UIWindowScene class]]) {
        DDLogDebug(@"Window Scene did dis-connect delegate %@", self);

        [self cleanupWindow];
    }
}

- (NSUserActivity *)stateRestorationActivityForScene:(UIScene *)scene API_AVAILABLE(ios(13.0));
{
    return self.wireframe.userActivity;
}
// TODO: autosave on backgrounding.

-(void)sceneWillResignActive:(UIScene *)scene API_AVAILABLE(ios(13.0));
{
    DDLogDebug(@"Will Resign Active");
    [self willResignActive];
}

-(void)sceneDidBecomeActive:(UIScene *)scene API_AVAILABLE(ios(13.0))
{
    [self didBecomeActive];
}

-(void)sceneDidEnterBackground:(UIScene *)scene API_AVAILABLE(ios(13.0))
{
    [self didEnterBackground];
}

-(void)sceneWillEnterForeground:(UIScene *)scene API_AVAILABLE(ios(13.0))
{
    [self willEnterForeground];
}

@end


NSString* const BSSpeechTimerMainScreenSceneConfiguration = @"com.basilsalad.speechtimer.scene.default";

