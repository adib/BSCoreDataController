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
    [self.output setNavigationTitle:NSLocalizedString(@"Welcome", @"Onboarding navigation title")];
    
    [self.output setContinueButtonTitle:NSLocalizedString(@"Next", @"Onboarding button title to continue to next screen.")];
    
    [self.output
     setOpeningSentence:NSLocalizedString(@"Thank you for installing Speech Timer.", @"Onboarding welcome screen opening sentence.")
     paragraph:NSLocalizedString(@"Speech Timer is designed to accompany the person serving the Timer role in a Toastmasters regular chapter meeting.", @"Onboarding welcome screen first paragraph after opening sentence.")];
    
    [self.output setTimeSignalTitle:NSLocalizedString(@"Automatic Time Signals", @"Onboarding Screen feature 1 overview title") description:NSLocalizedString(@"Enjoy the speech and Speech Timer will signal you when it’s time to alert the speaker.", @"Onboarding Screen feature 1 overview description")];

    [self.output setSpeakerFlagTitle:NSLocalizedString(@"Flag the Speaker", @"Onboarding Screen feature 2 overview title") description:NSLocalizedString(@"Use your device as signaling equipment by holding it upright with the screen facing the speaker.", @"Onboarding Screen feature 2 overview description")];

    [self.output setTimerReportTitle:NSLocalizedString(@"Timer's Report", @"Onboarding Screen feature 3 overview title") description:NSLocalizedString(@"Speech Timer will keep record of each speakers’ times and speech types for you to deliver the report.", @"Onboarding Screen feature 3 overview description")];
}

@end
