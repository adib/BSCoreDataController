//
//  BSSpeechTimerMainScreenPresenter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 23/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <UIKit/UIKit.h>

#import "BSSpeechTimerMainScreenPresenter.h"

@implementation BSSpeechTimerMainScreenPresenter

- (void)encodeRestorableStateWithCoder:(NSCoder *)coder
{
    
}

- (void)decodeRestorableStateWithCoder:(NSCoder *)coder
{
    
}

- (void)applicationFinishedRestoringState
{
    
}

- (void)traitCollectionDidChange:(UITraitCollection *)previousTraitCollection into:(UITraitCollection*) currentTraitCollection
{
    BSSpeechTimerMainScreenMode newMode = currentTraitCollection.horizontalSizeClass == UIUserInterfaceSizeClassCompact;
    if(_currentMode != newMode) {
        BSSpeechTimerMainScreenMode oldMode = _currentMode;
        [self.output presenter:self didChangeModeFrom:oldMode];
    }
}

@synthesize currentMode = _currentMode;

@end
