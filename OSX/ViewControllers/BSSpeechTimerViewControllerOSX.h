//
//  BSSpeechTimerViewControllerOSX.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 03-07-13.
//
//

#import <Cocoa/Cocoa.h>

@interface BSSpeechTimerViewControllerOSX : NSViewController


@property (nonatomic,weak) NSTextField* timerIndicatorGreenLabel;
@property (nonatomic,weak) NSTextField* timerIndicatorYellowLabel;
@property (nonatomic,weak) NSTextField* timerIndicatorRedLabel;

@property (nonatomic,weak) NSTextField* timerNumericDisplayLabel;

@property (nonatomic,weak) NSProgressIndicator* timerProgressView;
@property (nonatomic,weak) NSTextField* timerProgressStopLabel;

@property (nonatomic,weak) NSButton* speechTypeSelectionButton;
@property (nonatomic,weak) NSButton* startButton;
@property (nonatomic,weak) NSButton* stopButton;


@property (nonatomic,weak) NSButton* oratorNameButton;



@end
