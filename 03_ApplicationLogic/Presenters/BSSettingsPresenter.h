//
//  BSSettingsPresenter.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 10/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol BSSettingsPresenterOutput;
@protocol BSSettingsLogicAnalytics;
@class BSProductItemViewModel;
@class BSProductItemInteractor;


NS_ASSUME_NONNULL_BEGIN

@interface BSSettingsPresenter : NSObject


-(instancetype) initWithAnalytics:(id<BSSettingsLogicAnalytics>) analytics  productItemInteractor:(BSProductItemInteractor*) interactor;

@property (nonatomic, weak) id<BSSettingsPresenterOutput> output;

-(void) commandRestoreTransactions;

-(void) commandShowTips;

-(void) commandShowAppStore;

-(void) commandUpdateTimeMarkAlertEnabled:(BOOL) enabled;

-(void) commandUpdateLiftToFlagEnabled:(BOOL) enabled;

-(void) commandPurchaseProductItemAtIndex:(NSUInteger) index;

-(void) commandRefreshProductItems;

-(BOOL) statusTimeMarkAlertEnabled;

-(BOOL) statusLiftToFlagEnabled;

-(NSUInteger) countOfProductItems;

-(BSProductItemViewModel*) productItemAtIndex:(NSUInteger) index;


@end


@protocol BSSettingsPresenterOutput

-(void) presenter:(BSSettingsPresenter*) presenter didUpdateProductItemAtIndex:(NSUInteger) index;

-(void) presenter:(BSSettingsPresenter*) presenter didInsertProductItemAtIndex:(NSUInteger) index;

-(void) presenter:(BSSettingsPresenter*) presenter didDeleteProductItemAtIndex:(NSUInteger) index;


@end

NS_ASSUME_NONNULL_END
