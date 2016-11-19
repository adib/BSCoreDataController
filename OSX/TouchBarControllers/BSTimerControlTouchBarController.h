//
//  BSTimerControlTouchBarController.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 16/11/16.
//  Copyright © 2016 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>


NS_ASSUME_NONNULL_BEGIN

@class BSSpeechTimerLogic;

typedef enum {
    BSTimerControlTouchBarModeBigDisplay,
    BSTimerControlTouchBarModeMiniControls
} BSTimerControlTouchBarMode;

@interface BSTimerControlTouchBarController : NSObject<NSTouchBarDelegate>

- (NSTouchBar *)makeTouchBar;

- (nullable NSTouchBarItem *)touchBar:(NSTouchBar *)touchBar makeItemForIdentifier:(NSTouchBarItemIdentifier)identifier;

@property (nonatomic,weak) BSSpeechTimerLogic* speechTimerLogic;

@property (nonatomic) BSTimerControlTouchBarMode touchBarMode;

@property (nonatomic,weak) id timerControlTarget;


@end



NS_ASSUME_NONNULL_END
