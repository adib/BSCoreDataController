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

@interface BSSpeechTimerMainScreenPresenter ()

@property (nonatomic, readonly, strong) id<BSSpeechTimerMainScreenRouter> wireframe;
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
        UIViewController* content = [self.wireframe newContentViewControllerForActivity:self.lastActivity traits:current];
        [self.output configureContentViewController:content];
    }
}


@synthesize wireframe = _wireframe;

@end
