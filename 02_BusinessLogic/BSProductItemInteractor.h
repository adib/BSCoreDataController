//
//  BSProductItemInteractor.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 16/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol BSProductItemInteractorOutput;
@protocol BSProductItemMaster;
@protocol BSProductItemDisplay;
@protocol BSProductItemDataStore;

NS_ASSUME_NONNULL_BEGIN


typedef enum {
    BSProductItemPriceDisplayModePriceString,
    BSProductItemPriceDisplayModePriceStringStrikethrough,
    BSProductItemPriceDisplayModeCheckmark
} BSProductItemPriceDisplayMode;


@interface BSProductItemInteractor : NSObject

@property (nonatomic, weak) id<BSProductItemInteractorOutput> output;

-(instancetype) initWithDataStore:(id<BSProductItemDataStore>) dataStore;

-(void) refreshProductItems;

-(BSProductItemPriceDisplayMode) priceDisplayModeForProductItemIdentifier:(NSString*) productItemIdentifier;
-(NSString* _Nullable) descriptionForProductItemIdentifier:(NSString*) productItemIdentifier;
-(NSString* _Nullable) titleForProductItemIdentifier:(NSString*) productItemIdentifier;

-(void) productItemIdentifier:(NSString*) productItemIdentifier getPriceLocale:(NSLocale* _Nullable*_Nullable) priceLocale getPrice:(NSDecimalNumber*_Nullable*_Nullable) price;

-(BOOL) shouldDisplayProductItemIdentifier:(NSString*) productItemIdentifier;

-(void) purchaseProductItemIdentifier:(NSString*) productIdentifier purchaseResult:(void(^)(BOOL isPurchased)) resultHandler;

-(void) restoreTransactions;

@end


@protocol BSProductItemInteractorOutput

-(void) productItemInteractor:(BSProductItemInteractor*) interactor didUpdateProductItemIdentifier:(NSString*) productItemIdentifier;


@end


@protocol BSProductItemMaster

@property(nonatomic, readonly) NSString *productIdentifier;

@property(nonatomic, readonly) NSString *localizedDescription;

@property(nonatomic, readonly) NSString *localizedTitle;

@property(nonatomic, readonly) NSLocale *priceLocale;

@property(nonatomic, readonly) NSDecimalNumber *price;

@end


typedef void (^BSProductItemResultReceiver)(NSArray<id<BSProductItemMaster>>* results);

@protocol BSProductItemDataStore

-(void) refreshProductItemsWithIdentifiers:(NSSet<NSString*>*) productIdentifiers completionHandler:(BSProductItemResultReceiver) receiver;

-(void) validatePurchaseOfProductItemsWithIdentifiers:(NSSet<NSString*>*) productIdentifiers validationReceiver:(void(^)(NSSet<NSString*>* purchasedProducts, NSSet<NSString*>* unPurchasedProducts)) resultHandler;

-(void) purchaseProductItemIdentifier:(NSString*) productIdentifier purchaseResult:(void(^)(BOOL isPyrch)) resultHandler;

-(void) fetchValidDisplayDatesOfProductItemIdentifiers:(NSSet<NSString*>*) productIdentifiers completionHandler:(void(^)(NSDictionary<NSString*,NSDate*>* displayDates)) completionHandler;

-(void) restoreTransactions;
@end

NS_ASSUME_NONNULL_END
