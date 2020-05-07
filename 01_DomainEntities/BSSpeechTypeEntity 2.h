//
//  BSSpeechTypeEntity.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 26/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@protocol BSSpeechTypeEntity

@property (nonatomic, strong) NSString* speechTypeName;
@property (nonatomic, strong) NSNumber* timeMarkGreen;
@property (nonatomic, strong) NSNumber* timeMarkYellow;
@property (nonatomic, strong) NSNumber* timeMarkRed;
@property (nonatomic, strong) NSNumber* timeMarkBlink;

@property (nonatomic,readonly) NSString* timeMarkGreenLabel;
@property (nonatomic,readonly) NSString* timeMarkYellowLabel;
@property (nonatomic,readonly) NSString* timeMarkRedLabel;
@property (nonatomic,readonly) NSString* timeMarkBlinkLabel;
@property (nonatomic,readonly) NSString* timeMarkStopLabel;

-(NSTimeInterval) timeMarkStopValue;

@end

NS_ASSUME_NONNULL_END
