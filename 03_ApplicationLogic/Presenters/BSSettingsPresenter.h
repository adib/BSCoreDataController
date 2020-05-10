//
//  BSSettingsPresenter.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 10/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol BSSettingsPresenterOutput;
@protocol BSSettingsLogicAnalytics;


NS_ASSUME_NONNULL_BEGIN

@interface BSSettingsPresenter : NSObject


-(instancetype) initWithAnalytics:(id<BSSettingsLogicAnalytics>) analytics;

@property (nonatomic, weak) id<BSSettingsPresenterOutput> output;

-(void) commandRestoreTransactions;

-(void) commandShowTips;

-(void) commandShowAppStore;

-(void) commandUpdateTimeMarkAlertEnabled:(BOOL) enabled;

-(void) commandUpdateLiftToFlagEnabled:(BOOL) enabled;


-(BOOL) statusTimeMarkAlertEnabled;

-(BOOL) statusLiftToFlagEnabled;

@end

NS_ASSUME_NONNULL_END

@protocol BSSettingsPresenterOutput


@end


