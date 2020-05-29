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

-(void) viewControllerDidAppear:(UIViewController*) ctrl;


@end


@protocol BSSpeechTimerMainScreenPresenterOutput

-(void) configureContentViewController:(UIViewController*) contentViewController;

@end

@protocol BSSpeechTimerMainScreenRouter

-(UIViewController*) newContentViewControllerForTraits:(UITraitCollection*) traits replacingViewController:(UIViewController* _Nullable) oldContent;

-(void) presentOnboardingFrom:(UIViewController*) invokingViewController;

@end

NS_ASSUME_NONNULL_END
