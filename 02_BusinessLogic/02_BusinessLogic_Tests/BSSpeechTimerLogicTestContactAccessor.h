//
//  BSSpeechTimerLogicTestContactAccessor.h
//  CommonLogicTests
//
//  Created by Sasmito Adibowo on 17/6/23.
//  Copyright © 2023 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

#import "BSSpeechTimerLogic.h"

NS_ASSUME_NONNULL_BEGIN

@interface BSSpeechTimerLogicTestContactAccessor : NSObject<BSSpeechTimerLogicContactAccessor>

-(void) addEmail:(NSString*) email forUnifiedContactIdentifier:(NSString*) contactIdentifier;

@end

NS_ASSUME_NONNULL_END
