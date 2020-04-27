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

@protocol BSSpeechTimerMainScreenRouter;




NS_ASSUME_NONNULL_BEGIN


@interface BSSpeechTimerMainScreenPresenter : NSObject

@property (nonatomic, weak) id<BSSpeechTimerMainScreenPresenterOutput> output;


-(instancetype) initWithWireframe:(id<BSSpeechTimerMainScreenRouter>) wireframe;
-(void) traitCollectionDidChangeTo:(UITraitCollection*) current from:(UITraitCollection* _Nullable) previous;

@property (nonatomic, strong, nullable) NSUserActivity* lastActivity;


@end


@protocol BSSpeechTimerMainScreenPresenterOutput

-(void) configureContentViewController:(UIViewController*) contentViewController;

@end

@protocol BSSpeechTimerMainScreenRouter

-(UIViewController*) newContentViewControllerForActivity:(NSUserActivity* _Nullable) activity traits:(UITraitCollection*) traits;

@end

NS_ASSUME_NONNULL_END
