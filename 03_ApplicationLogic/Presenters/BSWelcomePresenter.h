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

@end


@protocol BSWelcomePresenterOutput


-(void) setNavigationTitle:(NSString*) title;

-(void) setContinueButtonTitle:(NSString*) title;

-(void) setOpeningSentence:(NSString*) openingSentence paragraph:(NSString*) paragraph;


-(void) setTimeSignalTitle:(NSString*) title description:(NSString*) description;

-(void) setSpeakerFlagTitle:(NSString*) title description:(NSString*) description;

-(void) setTimerReportTitle:(NSString*) title description:(NSString*) description;

//-(void) setTimer

@end

NS_ASSUME_NONNULL_END
