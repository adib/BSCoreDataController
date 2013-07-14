//
//  BSTimerPickerViewIOS.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 13-07-13.
//
//

#import <UIKit/UIKit.h>

// ---
@class BSTimerPickerViewIOS;
// ---

@protocol BSTimerPickerViewIOSDelegate <NSObject>

-(void) timerPickerViewSelectedTimeDidChange:(BSTimerPickerViewIOS*) timerPickerView;

@end

// ---
@interface BSTimerPickerViewIOS : UIView

@property (nonatomic) NSTimeInterval selectedTime;

@property (nonatomic,weak) id<BSTimerPickerViewIOSDelegate> delegate;

@end
