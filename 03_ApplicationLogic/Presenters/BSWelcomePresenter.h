//
//  BSWelcomePresenter.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 17/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol BSWelcomePresenterOutput;

NS_ASSUME_NONNULL_BEGIN

@interface BSWelcomePresenter : NSObject

-(void) setupOutput;

@property (nonatomic, weak) id<BSWelcomePresenterOutput> output;

@property (nonatomic, readonly) NSString* navigationTitle;

@property (nonatomic, readonly) NSString* continueButtonTitle;

@property (nonatomic, readonly) NSString* openingSentence;

@property (nonatomic, readonly) NSString* openingParagraph;

@property (nonatomic, readonly) NSString* timeSignalTitle;

@property (nonatomic, readonly) NSString* timeSignalDescription;

@property (nonatomic, readonly) NSString* speakerFlagTitle;

@property (nonatomic, readonly) NSString* speakerFlagDescription;

@property (nonatomic, readonly) NSString* timerReportTitle;

@property (nonatomic, readonly) NSString* timerReportDescription;


@end


@protocol BSWelcomePresenterOutput

-(void) welcomePresenterDidUpdateNavigationTitle:(BSWelcomePresenter*) presenter;

-(void) welcomePresenterDidUpdateContinueButton:(BSWelcomePresenter*) presenter;

-(void) welcomePresenterDidUpdateOpeningSentence:(BSWelcomePresenter*) presenter;

-(void) welcomePresenterDidUpdateOpeningParagraph:(BSWelcomePresenter*) presenter;

-(void) welcomePresenterDidUpdateTimeSignalTitle:(BSWelcomePresenter*) presenter;
-(void) welcomePresenterDidUpdateTimeSignalDescription:(BSWelcomePresenter*) presenter;

-(void) welcomePresenterDidUpdateSpeakerFlagTitle:(BSWelcomePresenter*) presenter;
-(void) welcomePresenterDidUpdateSpeakerFlagDescription:(BSWelcomePresenter*) presenter;

-(void) welcomePresenterDidUpdateTimerReportTitle:(BSWelcomePresenter*) presenter;
-(void) welcomePresenterDidUpdateTimerReportDescription:(BSWelcomePresenter*) presenter;

@end

NS_ASSUME_NONNULL_END
