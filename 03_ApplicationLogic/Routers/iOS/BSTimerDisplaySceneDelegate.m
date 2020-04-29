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
@property (nonatomic, strong) BSTimerDisplayScreenWireframe* wireframe;
@end

BSSpeechTimerDataController* BSTimerDisplaySceneDelegate_dataController = nil;


@implementation BSTimerDisplaySceneDelegate

-(void) configureWindowWithSessionIdentifier:(NSString*) sessionIdentifier restorationActivity:(NSUserActivity* _Nullable) activity
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    UIWindow* window = self.window;
    window.backgroundColor = params[@"defaultBackgroundColor"];
    window.opaque = YES;
    window.tintColor = params[@"tintColor"];
    
    BSTimerDisplayScreenWireframe* wireframe = self.wireframe;
    if (!wireframe || ![sessionIdentifier isEqual:wireframe.sessionIdentifier]) {
        wireframe = [[BSTimerDisplayScreenWireframe alloc] initWithSessionIdentifier:sessionIdentifier];
    }
    window.rootViewController = [wireframe newInitialViewControllerWithStateRestorationActivity:activity];
    self.wireframe = wireframe;

}

// MARK: - BSBackwardCompatibleSceneDelegate

-(void) setupWindowForScreen:(UIScreen*) screen;
{
    CGRect screenBounds = [screen bounds];
    UIWindow* window = [[UIWindow alloc] initWithFrame:screenBounds];
    window.screen = screen;
    self.window = window;
    
    [self configureWindowWithSessionIdentifier:[[NSUUID UUID] UUIDString] restorationActivity:nil];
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
        [self configureWindowWithSessionIdentifier:session.persistentIdentifier  restorationActivity:session.stateRestorationActivity];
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

