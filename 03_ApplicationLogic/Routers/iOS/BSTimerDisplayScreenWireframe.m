//
//  BSTimerDisplayScreenWireframe.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 27/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import "BSTimerDisplayScreenWireframe.h"

#import "BSSpeechTimerViewController_Ext.h"
#import "BSSpeechTimerPresenter.h"

@interface BSTimerDisplayScreenWireframe()

@property(nonatomic,readonly) id<NSCoding> sessionIdentifier;

@end



@implementation BSTimerDisplayScreenWireframe

-(instancetype) initWithSessionIdentifier:(id<NSCoding>)sessionIdentifier
{
    if(self = [super init]) {
        _sessionIdentifier = sessionIdentifier;
    }
    return self;
}

// MARK: - Factories

-(UIViewController*) newInitialViewControllerWithStateRestorationActivity:(NSUserActivity*) restorationActivity
{
    // TODO: handle restorationActivity
    return [self newSpeechTimerViewController];
}

-(BSSpeechTimerViewControllerIOS *) newSpeechTimerViewController
{
    BSSpeechTimerViewControllerIOS* ctrl = [BSSpeechTimerViewController_Ext new];
    BSSpeechTimerPresenter* lastActivePresenter = [BSSpeechTimerPresenter lastActivePresenter];
    if (lastActivePresenter) {
        ctrl.presenter = [lastActivePresenter copyWithRouter:nil];
    }
    return ctrl;

}


// MARK: - Property Access

@synthesize sessionIdentifier = _sessionIdentifier;

@end
