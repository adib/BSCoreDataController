//
//  BSSpeechTimerMainScreenPresenter.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 23/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol BSSpeechTimerMainScreenPresenterOutput;
@class BSSpeechTimerLogic;
@class BSSpeechHistoryLogic;
@class BSSpeechConfigLogic;

typedef enum {
    BSSpeechTimerMainScreenModeUnknown,
    BSSpeechTimerMainScreenModePhone,
    BSSpeechTimerMainScreenModePad
} BSSpeechTimerMainScreenMode;




NS_ASSUME_NONNULL_BEGIN


@interface BSSpeechTimerMainScreenPresenter : NSObject

@property (nonatomic, weak) id<BSSpeechTimerMainScreenPresenterOutput> output;

@property (nonatomic, readonly) BSSpeechTimerMainScreenMode currentMode;

- (void)encodeRestorableStateWithCoder:(NSCoder *)coder;
- (void)decodeRestorableStateWithCoder:(NSCoder *)coder;

- (void)applicationFinishedRestoringState;

- (void)traitCollectionDidChange:(UITraitCollection *)previousTraitCollection into:(UITraitCollection*) currentTraitCollection;


@end


@protocol BSSpeechTimerMainScreenPresenterOutput

-(void) presenter:(BSSpeechTimerMainScreenPresenter*) presenter didChangeModeFrom:(BSSpeechTimerMainScreenMode) previousMode;

@end

NS_ASSUME_NONNULL_END
