//
//  BSTimerDisplaySceneDelegate.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 26/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import "BSTimerDisplaySceneDelegate.h"
#import "BSTimerDisplayScreenWireframe.h"
#import "BSUserInterfaceDefaults.h"

@interface BSTimerDisplaySceneDelegate()
@property (nonatomic, strong) UIWindow* window;
@property (nonatomic, strong, null_resettable) BSTimerDisplayScreenWireframe* wireframe;
@end

BSSpeechTimerDataController* BSTimerDisplaySceneDelegate_dataController = nil;


@implementation BSTimerDisplaySceneDelegate

-(void) configureWindowWithRestorationActivity:(NSUserActivity* _Nullable) activity
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    UIWindow* window = self.window;
    window.backgroundColor = params[@"defaultBackgroundColor"];
    window.opaque = YES;
    window.tintColor = params[@"tintColor"];
    
    window.rootViewController = [self.wireframe newInitialViewControllerWithStateRestorationActivity:activity];
}

// MARK: - Properties

@synthesize wireframe = _wireframe;

-(BSTimerDisplayScreenWireframe *)wireframe
{
    if (!_wireframe) {
        _wireframe = [BSTimerDisplayScreenWireframe new];
    }
    return _wireframe;
}

// MARK: - BSBackwardCompatibleSceneDelegate

-(void) setupWindowForScreen:(UIScreen*) screen stateRestorationActivity:(NSUserActivity* _Nullable) userActivity;
{
    CGRect screenBounds = [screen bounds];
    UIWindow* window = [[UIWindow alloc] initWithFrame:screenBounds];
    window.screen = screen;
    self.window = window;
    
    [self configureWindowWithRestorationActivity:userActivity];
    [window makeKeyAndVisible];
}

-(void) cleanupWindow;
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
        // There is only one scene display per external display – even if the user switch between multiple scenes scenes.
        // Thus there's no need to cater one scene in the external display versus the one in the
        [self configureWindowWithRestorationActivity:session.stateRestorationActivity];
        [window makeKeyAndVisible];
    }
}

- (void)sceneDidDisconnect:(UIScene *)scene API_AVAILABLE(ios(13.0));
{
    if([scene isKindOfClass:[UIWindowScene class]]) {
        [self cleanupWindow];
    }
}

@end


NSString* const BSTimerDisplaySceneConfiguration = @"com.basilsalad.speechtimer.scene.timer-display";

