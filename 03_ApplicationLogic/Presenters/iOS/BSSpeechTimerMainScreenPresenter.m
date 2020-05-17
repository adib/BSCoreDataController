//
//  BSSpeechTimerMainScreenPresenter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 23/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BSSpeechTimerMainScreenWireframe.h"
#import "BSSpeechTimerMainScreenPresenter.h"
#import "SpeechTimerConstants.h"

@interface BSSpeechTimerMainScreenPresenter ()

@property (nonatomic, readonly, strong) id<BSSpeechTimerMainScreenRouter> wireframe;

@property (nonatomic, strong) UIViewController* contentViewController;

@end


@implementation BSSpeechTimerMainScreenPresenter

-(instancetype) initWithWireframe:(id<BSSpeechTimerMainScreenRouter>) wireframe;
{
    if(self = [super init]) {
        _wireframe = wireframe;
    }
    return self;
}


-(void) traitCollectionDidChangeTo:(UITraitCollection*) current from:(UITraitCollection* _Nullable) previous;
{
    if(previous == nil || current.horizontalSizeClass != previous.horizontalSizeClass) {
        UIViewController* oldContent = self.contentViewController;
        UIViewController* newContent = [self.wireframe newContentViewControllerForTraits:current replacingViewController:oldContent];
        [self.output configureContentViewController:newContent];
        self.contentViewController = newContent;
    }
}


@synthesize wireframe = _wireframe;

-(void) viewControllerDidAppear:(UIViewController*) ctrl;
{
    // TODO: check User Defaults whether to show onboarding or not.
    NSUserDefaults* userDefaults = [NSUserDefaults standardUserDefaults];
    if (![userDefaults boolForKey:BSSpeechTimerPrefKeyOnboardingCompleted]) {
        [self.wireframe presentOnboardingFrom:ctrl];
    }
}

@end
