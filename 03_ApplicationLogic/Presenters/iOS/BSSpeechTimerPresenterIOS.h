//
//  BSSpeechTimerPresenter.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

#import "BSSpeechTimeEntity.h"

@class BSSpeechTimerLogic;

@protocol BSSpeechTimerPresenterOutput;
@protocol BSSpeechTimerRouter;
@protocol BSOratorIdentity;
@protocol BSSpeechTypeEntity;
@protocol BSPresentationController;

NS_ASSUME_NONNULL_BEGIN

@interface BSSpeechTimerPresenterIOS : NSObject

-(instancetype) initWithLogic:(BSSpeechTimerLogic*) logic router:(id<BSSpeechTimerRouter>) router;

@property (nonatomic, weak) id<BSSpeechTimerPresenterOutput> output;

-(void) showSpeechTypeSelectionFrom:(id<BSPresentationController>) sourceController;

-(void) showSpeechHistoryFrom:(id<BSPresentationController>) sourceController;
-(void) showSpeechConfigFrom:(id<BSPresentationController>) sourceController;
-(void) showSettingsFrom:(id<BSPresentationController>) sourceController;


-(void) greeenButtonPressedFrom:(id<BSPresentationController>) sourceController;
-(void) redButtonPressedFrom:(id<BSPresentationController>) sourceController;

@end


@protocol BSSpeechTimerPresenterOutput

-(void) updateGreenButton:(BSSpeechTimerControlButtonState) greenButtonState redButton:(BSSpeechTimerControlButtonState) redButtonState;

-(void) updateSpeechTypeName:(NSString*) speechTypeName oratorName:(NSString*) oratorName;

-(void) updateTimeDisplay:(NSTimeInterval) displayedTime showTimeSeparator:(BOOL) showSeparator currentProgress:(float) progress;

-(void) updateTimeIndicatorGreenLabel:(NSString*) timeMarkGreenLabel yellowLabel:(NSString*) timeMarkYellowLabel redLabel:(NSString*) timeMarkRedLabel;

-(void) updateTimeMarkFrom:(BSSpeechTimeMark) lastTimeMark into:(BSSpeechTimeMark) currentTimeMark;

@end


@protocol BSSpeechTimerRouter

-(void) showSelectSpeeechTypeFrom:(id<BSPresentationController>) sourceController selectionHandler:(void (^) (_Nullable id<BSSpeechTypeEntity> selectedSpeechType, _Nullable id<BSOratorIdentity> selectedOrator)) selectionHandler;

-(void) showSpeechHistoryFrom:(id<BSPresentationController>) sourceController;

-(void) showSpeechConfigFrom:(id<BSPresentationController>) sourceController;
-(void) showSettingsFrom:(id<BSPresentationController>) sourceController;


@end

NS_ASSUME_NONNULL_END

