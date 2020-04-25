//
//  BSSpeechTimerPresenter.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

@class BSSpeechTimerLogic;
@protocol BSSpeechTimerPresenterOutput;

NS_ASSUME_NONNULL_BEGIN

@interface BSSpeechTimerPresenterIOS : NSObject

-(instancetype) initWithLogic:(BSSpeechTimerLogic*) logic;

@property (nonatomic, weak) id<BSSpeechTimerPresenterOutput> output;

@end

@protocol BSSpeechTimerPresenterOutput

@end

NS_ASSUME_NONNULL_END
