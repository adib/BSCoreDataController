//
//  BSProductItemInteractor.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 16/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import "BSProductItemInteractor.h"
#import "BSPangaturKeluwihan.h"

#import "SpeechTimerConstants.h"

@interface BSProductItemInteractor()

@property (nonatomic, readonly) NSMutableDictionary<NSString*,id<BSProductItemMaster>>* productItems;

@property (nonatomic, strong) NSDictionary<NSString*,NSDate*>* productDisplayDates;

@property (nonatomic, readonly) NSMutableSet<NSString*>* purchasedProductItemIdentifiers;

@property (nonatomic, readonly) id<BSProductItemDataStore> dataStore;

@end


@implementation BSProductItemInteractor

-(instancetype) initWithDataStore:(id<BSProductItemDataStore>) dataStore;
{
    if (self = [super init]) {
        _dataStore = dataStore;
        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
        [nc addObserver:self selector:@selector(featureValidation:) name:BSFMFeatureValidationNotification object:nil];
    }
    return self;
}

-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

-(NSDate*) currentDate
{
    return [NSDate date];
}


-(BSProductItemPriceDisplayMode) priceDisplayModeForProductItemIdentifier:(NSString*) productItemIdentifier
{
    BOOL productIsPurchased = [self.purchasedProductItemIdentifiers containsObject:productItemIdentifier];
    if (productIsPurchased) {
        return BSProductItemPriceDisplayModeCheckmark;
    }
    if ([BSSpeechTimerInAppCustomSpeechTypesProductID isEqual:productItemIdentifier]) {
        BOOL shouldDisplayPromo = [self shouldDisplayProductItemIdentifier:BSSpeechTimerInAppCustomSpeechTypesPromotionProductID];
        if (shouldDisplayPromo) {
            return BSProductItemPriceDisplayModePriceStringStrikethrough;
        }
    }
    return BSProductItemPriceDisplayModePriceString;
}


-(BOOL) shouldDisplayProductItemIdentifier:(NSString*) productItemIdentifier
{
    id<BSProductItemMaster> product = self.productItems[productItemIdentifier];
    if (!product) {
        return NO;
    }

    BOOL productIsPurchased = [self.purchasedProductItemIdentifiers containsObject:productItemIdentifier];
    if (productIsPurchased) {
        return YES;
    }
    if ([BSSpeechTimerInAppCustomSpeechTypesPromotionProductID isEqual:productItemIdentifier]) {
        // promotion product
        BOOL nonPromoIsPurchased = [self.purchasedProductItemIdentifiers containsObject:BSSpeechTimerInAppCustomSpeechTypesProductID];
        if (nonPromoIsPurchased) {
            return NO;
        }
        NSDate* displayDate = [self.productDisplayDates objectForKey:productItemIdentifier];
        if (!displayDate) {
            return NO;
        }
        NSDate* currentDate = [self currentDate];
        if ([currentDate timeIntervalSinceDate:displayDate] > 0) {
            // already expired
            return NO;
        }
    }
    return YES;
}


-(NSString* _Nullable) descriptionForProductItemIdentifier:(NSString*) productItemIdentifier;
{
    id<BSProductItemMaster> product = self.productItems[productItemIdentifier];
    if (!product) {
        return nil;
    }
    return product.localizedDescription;
}


-(NSString* _Nullable) titleForProductItemIdentifier:(NSString*) productItemIdentifier;
{
    id<BSProductItemMaster> product = self.productItems[productItemIdentifier];
    if (!product) {
        return nil;
    }
    return product.localizedTitle;
}


-(void) productItemIdentifier:(NSString*) productItemIdentifier getPriceLocale:(NSLocale* _Nullable*_Nullable) priceLocale getPrice:(NSDecimalNumber*_Nullable*_Nullable) price;
{
    id<BSProductItemMaster> product = self.productItems[productItemIdentifier];
    if (!product) {
        return;
    }
    if (priceLocale) {
        *priceLocale = product.priceLocale;
    }
    if (price) {
        *price = product.price;
    }
}

-(void) purchaseProductItemIdentifier:(NSString*) productIdentifier purchaseResult:(void(^)(BOOL isPurchased)) resultHandler;
{
    [self.dataStore purchaseProductItemIdentifier:productIdentifier purchaseResult:^(BOOL isPurchased) {
        if (isPurchased) {
            [self.purchasedProductItemIdentifiers addObject:productIdentifier];
        } else {
            [self.purchasedProductItemIdentifiers removeObject:productIdentifier];
        }
        [self.output productItemInteractor:self didUpdateProductItemIdentifier:productIdentifier];
        resultHandler(isPurchased);
    }];
}


-(void) refreshProductItems
{
    NSMutableSet* productIdentifiers = [NSMutableSet setWithObjects:BSSpeechTimerInAppCustomSpeechTypesProductID, nil];
    
    // TODO: make a web call to check BSSpeechTimerInAppCustomSpeechTypesPromotionProductID
    // TODO: refresh all receipts first by calling `BSFMValidateFeature` on all features
#if !(BETA_VERSION)
    [productIdentifiers addObject:BSSpeechTimerInAppCustomSpeechTypesPromotionProductID];
#endif

    [self.dataStore refreshProductItemsWithIdentifiers:productIdentifiers completionHandler:^(NSArray<id<BSProductItemMaster>> * _Nonnull results) {
        void(^updateProductStatus)(void) = ^{
            for (id<BSProductItemMaster> product in results) {
                [self.output productItemInteractor:self didUpdateProductItemIdentifier:product.productIdentifier];
            }
        };
        for (id<BSProductItemMaster> productItem in results) {
            NSString* productID = productItem.productIdentifier;
            [self.productItems setObject:productItem forKey:productID];
        }
            
#if !(BETA_VERSION)
        [self.dataStore validatePurchaseOfProductItemsWithIdentifiers:productIdentifiers validationReceiver:^(NSSet * _Nonnull purchasedProducts,NSSet* _Nonnull unPurchasedProducts) {
            for (NSString* productID in unPurchasedProducts) {
                [self.purchasedProductItemIdentifiers removeObject:productID];
            }
            for (NSString* productID in purchasedProducts) {
                [self.purchasedProductItemIdentifiers addObject:productID];
            }
            updateProductStatus();
        }];
#else
        updateProductStatus();
#endif
    }];
    
    [self.dataStore fetchValidDisplayDatesOfProductItemIdentifiers:productIdentifiers completionHandler:^(NSDictionary<NSString *,NSDate *> * _Nonnull displayDates) {
        self.productDisplayDates = displayDates;
        for (NSString* productID in [displayDates keyEnumerator]) {
            [self.output productItemInteractor:self didUpdateProductItemIdentifier:productID];
            if ([BSSpeechTimerInAppCustomSpeechTypesPromotionProductID isEqual:productID]) {
                [self.output productItemInteractor:self didUpdateProductItemIdentifier:BSSpeechTimerInAppCustomSpeechTypesProductID];
            }
        }
    }];
}

-(void) restoreTransactions
{
    [self.dataStore restoreTransactions];
}

// MARK: - Notification Handlers

-(void) featureValidation:(NSNotification*) notification {
    NSDictionary* userInfo = notification.userInfo;
    NSString* featureID = userInfo[BSFMFeatureIDKey];
    NSNumber* featureEnabled = userInfo[BSFMFeatureEnabledKey];
    if (![featureID isKindOfClass:[NSString class]] && ![featureEnabled isKindOfClass:[NSNumber class]]) {
        return;
    }
    if ([featureEnabled boolValue]) {
        [self.purchasedProductItemIdentifiers addObject:featureID];
    } else {
        [self.purchasedProductItemIdentifiers removeObject:featureID];
    }
    [self.output productItemInteractor:self didUpdateProductItemIdentifier:featureID];
    if ([BSSpeechTimerInAppCustomSpeechTypesProductID isEqual:featureID]) {
        [self.output productItemInteractor:self didUpdateProductItemIdentifier:BSSpeechTimerInAppCustomSpeechTypesPromotionProductID];
    } else if([BSSpeechTimerInAppCustomSpeechTypesPromotionProductID isEqual:featureID]) {
        [self.output productItemInteractor:self didUpdateProductItemIdentifier:BSSpeechTimerInAppCustomSpeechTypesPromotionProductID];
    }
}

// MARK: - Properties

@synthesize productItems = _productItems;

-(NSMutableDictionary<NSString*, id<BSProductItemMaster>> *)productItems
{
    if (!_productItems) {
        _productItems = [NSMutableDictionary new];
    }
    return _productItems;
}

@synthesize purchasedProductItemIdentifiers = _purchasedProductItemIdentifiers;

-(NSMutableSet<NSString *> *)purchasedProductItemIdentifiers
{
    if (!_purchasedProductItemIdentifiers) {
        _purchasedProductItemIdentifiers = [NSMutableSet new];
    }
    return _purchasedProductItemIdentifiers;
}

@end
