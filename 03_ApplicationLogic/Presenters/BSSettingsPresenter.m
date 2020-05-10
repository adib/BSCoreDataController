//
//  BSSettingsPresenter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 10/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import "BSSettingsPresenter.h"

@interface BSSettingsPresenter()
@property (nonatomic, weak) id<BSSettingsPresenterOutput> output;
@end

@implementation BSSettingsPresenter

-(instancetype)initWithOutput:(id<BSSettingsPresenterOutput>)output
{
    if (self = [super init]) {
        _output = output;
    }
    return self;
}
@end
