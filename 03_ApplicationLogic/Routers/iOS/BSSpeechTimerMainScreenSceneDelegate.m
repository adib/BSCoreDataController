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

@interface BSSpeechTimerMainScreenSceneDelegate()

@property (nonatomic, strong, nullable) UIWindow* window;

@property (nonatomic, strong, nullable) BSSpeechTimerMainScreenWireframe* wireframe;

@end

@implementation BSSpeechTimerMainScreenSceneDelegate

-(void) configureWindowWithSessionIdentifier:(id<NSCoding>) sessionIdentifier dataController:(BSSpeechTimerDataController*) dataController restorationActivity:(NSUserActivity* _Nullable) activity
{
    BSSpeechTimerMainScreenWireframe* wireframe = [[BSSpeechTimerMainScreenWireframe alloc] initWithSessionIdentifier:sessionIdentifier dataController:dataController];
    self.wireframe = wireframe;
    self.window.rootViewController = [wireframe newInitialViewControllerWithStateRestorationActivity:activity];
}

-(void) setupMainWindowForScreen:(UIScreen*) screen dataController:(BSSpeechTimerDataController*) dataController;
{
    UIWindow* window = [UIWindow new];
    window.screen = screen;
    self.window = window;
    
    [self configureWindowWithSessionIdentifier:[NSUUID UUID] dataController:dataController restorationActivity:nil];
    [window makeKeyAndVisible];
}


// MARK: - Properties
@synthesize window = _window;

@synthesize wireframe = _wireframe;


// TODO: UI Restoration?

// MARK: - UISceneDelegate

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions API_AVAILABLE(ios(13.0));
{
    if([scene isKindOfClass:[UIWindowScene class]]) {
        UIWindowScene* windowScene = (UIWindowScene*) scene;
        UIWindow* window = [[UIWindow alloc] initWithWindowScene:windowScene];
        self.window = window;
        BSSpeechTimerDataController* dataController = [session.userInfo objectForKey:BSSpeechTimerSceneDataController];
        if ([dataController isKindOfClass:[BSSpeechTimerDataController class]]) {
            [self configureWindowWithSessionIdentifier:session.persistentIdentifier dataController:dataController restorationActivity:session.stateRestorationActivity];
            [window makeKeyAndVisible];
        }
    }
}

- (void)sceneDidDisconnect:(UIScene *)scene API_AVAILABLE(ios(13.0));
{
    if([scene isKindOfClass:[UIWindowScene class]]) {
        self.window = nil;
        self.wireframe = nil;
    }
    
}


@end


NSString* const BSSpeechTimerSceneDataController = @"com.basilsalad.speech-timer.scene.dataController";
