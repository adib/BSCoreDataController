//
//  BSSpeechTimerPresenter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import "BSSpeechTimerPresenterIOS.h"

@interface BSSpeechTimerPresenterIOS()

@property (nonatomic, readonly, strong) BSSpeechTimerLogic* logic;

@end

@implementation BSSpeechTimerPresenterIOS

-(instancetype)initWithLogic:(BSSpeechTimerLogic *)logic
{
    if(self = [super init]) {
        _logic = logic;
    }
    return self;
}

#pragma mark Property Access

@synthesize logic = _logic;

@synthesize output = _output;
@end
