//
//  BSAppCenterAnalyticsAdapter.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 3/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

#import "BSSpeechTimerLogic.h"
#import "BSSpeechHistoryLogic.h"

NS_ASSUME_NONNULL_BEGIN

@interface BSAppCenterAnalyticsAdapter : NSObject<BSSpeechTimerLogicAnalytics, BSSpeechHistoryLogicAnalytics>

@end

NS_ASSUME_NONNULL_END
