//
//  BSWelcomePresenter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 17/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import "BSWelcomePresenter.h"

@implementation BSWelcomePresenter

-(void) setupOutput
{
    [self.output welcomePresenterDidUpdateNavigationTitle:self];
    [self.output welcomePresenterDidUpdateContinueButton:self];
    
    [self.output welcomePresenterDidUpdateOpeningSentence:self];
    [self.output welcomePresenterDidUpdateOpeningParagraph:self];
    
    [self.output welcomePresenterDidUpdateTimeSignalTitle:self];
    [self.output welcomePresenterDidUpdateTimeSignalDescription:self];

    [self.output welcomePresenterDidUpdateSpeakerFlagTitle:self];
    [self.output welcomePresenterDidUpdateSpeakerFlagDescription:self];


    [self.output welcomePresenterDidUpdateTimerReportTitle:self];
    [self.output welcomePresenterDidUpdateTimerReportDescription:self];

}

#pragma mark Property Access

-(NSString *)navigationTitle
{
    return NSLocalizedString(@"Welcome", @"Onboarding navigation title");
}

-(NSString *)continueButtonTitle
{
    return NSLocalizedString(@"Next", @"Onboarding button title to continue to next screen.");
}

- (NSString *)openingSentence
{
    return NSLocalizedString(@"Thank you for installing Speech Timer.", @"Onboarding welcome screen opening sentence.");
}

-(NSString *)openingParagraph
{
    return NSLocalizedString(@"Speech Timer is designed to accompany the person serving the Timer role in a Toastmasters regular chapter meeting.", @"Onboarding welcome screen first paragraph after opening sentence.");
}

-(NSString *)timeSignalTitle
{
    return NSLocalizedString(@"Automatic Time Signals", @"Onboarding Screen feature 1 overview title");
}

-(NSString *)timeSignalDescription
{
    return NSLocalizedString(@"Enjoy the speech and Speech Timer will signal you when it’s time to alert the speaker.", @"Onboarding Screen feature 1 overview description");
}


-(NSString *)speakerFlagTitle
{
    return NSLocalizedString(@"Flag the Speaker", @"Onboarding Screen feature 2 overview title");
}

-(NSString *)speakerFlagDescription
{
    return NSLocalizedString(@"Use your device as signaling equipment by holding it upright with the screen facing the speaker.", @"Onboarding Screen feature 2 overview description");
}

-(NSString *)timerReportTitle
{
    return NSLocalizedString(@"Timer's Report", @"Onboarding Screen feature 3 overview title");
}

-(NSString *)timerReportDescription
{
    return NSLocalizedString(@"Speech Timer will keep record of each speakers’ times and speech types for you to deliver the report.", @"Onboarding Screen feature 3 overview description");
}
@end
