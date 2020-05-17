//
//  BSSpeechTimerPresenter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//
#import <UserNotifications/UserNotifications.h>

#import "BSSpeechTimerPresenter.h"
#import "SpeechTimerConstants.h"

#import "BSSpeechTimerLogic.h"
#import "FoundationAdditionsMacros.h"

#import "BSSpeechTypeEntity.h"
#import "BSOratorIdentity.h"

@interface BSSpeechTimerPresenter()

@property (nonatomic, readonly, strong) BSSpeechTimerLogic* logic;
@property (nonatomic, readonly, strong) id<BSSpeechTimerRouter> router;

@end

BSSpeechTimerPresenter __weak* BSSpeechTimerPresenter_lastActive = nil;

@implementation BSSpeechTimerPresenter

-(instancetype)initWithLogic:(BSSpeechTimerLogic *)logic router:(id<BSSpeechTimerRouter>) router
{
    if(self = [super init]) {
        _logic = logic;
        _router = router;
        
        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
        [nc addObserver:self
               selector:@selector(documentAvailable:) name:BSSpeechTimerDataAvailableNotification object:nil];
        [nc addObserver:self selector:@selector(updateButtonTexts:) name:BSSpeechTimerLogicUpdateButtonTextsNotification object:nil];
        [nc addObserver:self selector:@selector(updateTimerLightsText:) name:BSSpeechTimerLogicUpdateTimerLightsTextNotification object:nil];
        [nc addObserver:self selector:@selector(updateTimerDisplay:) name:BSSpeechTimerLogicUpdateTimerDisplayNotification object:nil];
        [nc addObserver:self selector:@selector(updateTimeMark:) name:BSSpeechTimerLogicUpdateTimeMarkNotification object:nil];
        //[nc addObserver:self selector:@selector(uprightStatusChanged:) name:BSSpeechTimerMotionDeviceUprightStatusChanged object:nil];

    }
    return self;
}

-(instancetype) copyWithRouter:(id<BSSpeechTimerRouter> _Nullable) router;
{
    BSSpeechTimerPresenter* copy = [[[self class] alloc] initWithLogic:self.logic router:router];
    return copy;
}


-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

-(void) greeenButtonPressedFrom:(id<BSPresentationController>) sourceController;
{
    if(self.logic.speechType == nil) {
        [self showSpeechTypeSelectionFrom:sourceController];
        return;
    }

    if (![self.logic greenButtonPressed:self]) {
        [self showSpeechTypeSelectionFrom:sourceController];
        return;
    }
}


-(void) redButtonPressedFrom:(id<BSPresentationController>) sourceController;
{
    if(self.logic.speechType == nil) {
        [self showSpeechTypeSelectionFrom:sourceController];
        return;
    }

    if (![self.logic redButtonPressed:self]) {
        [self showSpeechTypeSelectionFrom:sourceController];
        return;
    }
}

-(void) showSpeechTypeSelectionFrom:(id<BSPresentationController>) sourceController;
{
    void (^speechTypeSelectionBlock)(void) = ^{
        BSSpeechTimerPresenter __weak* weakSelf = self;
        [self.router showSelectSpeeechTypeFrom:sourceController selectionHandler:^(id<BSSpeechTypeEntity>  _Nullable selectedSpeechType, id<BSOratorIdentity>  _Nullable selectedOrator) {
            BSSpeechTimerPresenter* strongSelf = weakSelf;
            if (!strongSelf) {
                return;
            }
            if (selectedSpeechType) {
                strongSelf.logic.speechType = selectedSpeechType;
            }
            if (selectedOrator) {
                [strongSelf.logic setOratorName:selectedOrator.oratorName unifiedContactIdentifier:selectedOrator.unifiedContactIdentifier];
            }
        }];
    };
    speechTypeSelectionBlock();
}

-(void) showSpeechHistoryFrom:(id<BSPresentationController>) sourceController;
{
    [self.router showSpeechHistoryFrom:sourceController];
}



-(void) showSpeechConfigFrom:(id<BSPresentationController>) sourceController
{
    [self.router showSpeechConfigFrom:sourceController];
}

-(void) showSettingsFrom:(id<BSPresentationController>) sourceController
{
    [self.router showSettingsFrom:sourceController];
}


-(void) didBecomeActive;
{
    if (BSSpeechTimerPresenter_lastActive != self) {
        BSSpeechTimerPresenter_lastActive = self;
        [[NSNotificationCenter defaultCenter] postNotificationName:BSSpeechTimerDidActivateNotification object:self];
    }
}

-(void) refreshPresentation;
{
    [self updateTimeMark:nil];
    [self updateButtonTexts:nil];
    [self updateTimerDisplay:nil];
    [self updateTimerLightsText:nil];
}


#pragma mark Property Access

@synthesize logic = _logic;

@synthesize output = _output;

@synthesize router = _router;



+(instancetype)lastActivePresenter
{
    return BSSpeechTimerPresenter_lastActive;
}


#pragma mark Notification Handlers


-(void) updateButtonTexts:(NSNotification*) notification
{
    BSSpeechTimerLogic* logic = self.logic;
    if (notification && notification.object != logic) {
        return;
    }
    
    [self.output updateGreenButton:logic.greenButtonState redButton:logic.redButtonState];
    id<BSSpeechLogEntry> speechLog = logic.speechLog;
    if (speechLog) {
        [self.output updateSpeechTypeName:speechLog.speechTypeName oratorName:speechLog.oratorName];
    }
}


-(void) updateTimerLightsText:(NSNotification*) notification
{
    BSSpeechTimerLogic* timerLogic = self.logic;
    if (notification && notification.object != timerLogic) {
        return;
    }

    id<BSSpeechLogEntry> speechLog = timerLogic.speechLog;
    if (speechLog) {
        [self.output updateTimeIndicatorGreenValue:speechLog.timeMarkGreenValue  yellowValue:speechLog.timeMarkYellowValue redValue:speechLog.timeMarkRedValue blinkValue:speechLog.timeMarkBlinkValue];
    }
}


-(void) updateTimerDisplay:(NSNotification*) notification
{
    BSSpeechTimerLogic* timerLogic = self.logic;
    if (notification && notification.object != timerLogic) {
        return;
    }
    id<BSSpeechLogEntry> speechLog = timerLogic.speechLog;
    if (speechLog) {
        [self.output updateTimeDisplay:speechLog.currentTime showTimeSeparator:timerLogic.showTimeSeparator currentProgress:timerLogic.currentProgress];
    }
}


-(void) updateTimeMark:(NSNotification*) notification
{
    BSSpeechTimerLogic* timerLogic = self.logic;
    if (notification && notification.object != timerLogic) {
        return;
    }

    NSDictionary* userInfo = notification.userInfo;
    if (userInfo) {
        BSSpeechTimeMark lastTimeMark = [userInfo[BSSpeechTimerLogicPreviousTimeMarkKey] intValue];
        BSSpeechTimeMark currentTimeMark = [userInfo[BSSpeechTimerLogicCurrentTimeMarkKey] intValue];
        [self.output updateTimeMarkFrom:lastTimeMark into:currentTimeMark];
    } else {
        [self.output updateTimeMarkFrom:BSSpeechTimeMarkNone into:timerLogic.speechLog.currentTimeMark];
    }
}


-(void) documentAvailable:(NSNotification*) notification
{
    // The managed object context may not be available when state restoration is going on, thus we rely on this method to check it.
   // BSSpeechTimerDataController* ctrl = notification.object;
    [self.logic wakeUp];
    [self refreshPresentation];
}


@end


NSString* const BSSpeechTimerDidActivateNotification = @"com.basilsalad.speechtimer.didActivate";


