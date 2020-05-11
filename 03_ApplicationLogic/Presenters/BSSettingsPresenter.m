//
//  BSSettingsPresenter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 10/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <StoreKit/StoreKit.h>

#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
#endif

#import "SpeechTimerConstants.h"
#import "BSPangaturKeluwihan.h"

#import "BSSettingsPresenter.h"
#import "BSSettingsLogic.h"
#import "BSProductItemViewModel.h"
#import "BSAdvertisingManager.h"


@interface BSSettingsPresenter()<SKProductsRequestDelegate>

@property (nonatomic, strong, readonly) id<BSSettingsLogicAnalytics> analytics;

@property (nonatomic, strong, readonly) NSMutableArray<BSProductItemViewModel*>* productItems;

@property (nonatomic, strong, readonly) NSNumberFormatter* productPriceFormatter;

@end


@implementation BSSettingsPresenter

-(instancetype)initWithAnalytics:(id<BSSettingsLogicAnalytics>)analytics
{
    if(self = [super init]) {
        _analytics = analytics;
        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
        [nc addObserver:self selector:@selector(featureValidation:) name:BSFMFeatureValidationNotification object:nil];
    }
    return self;
}

-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

-(void) updateProductIdentifier:(NSString*) productID withValidationStatus:(BOOL) status
{
    [self.productItems enumerateObjectsUsingBlock:^(BSProductItemViewModel * _Nonnull productItem, NSUInteger idx, BOOL * _Nonnull stop) {
        if (![productID isEqual:productItem.productIdentifier]) {
            return;
        }
        if (status && productItem.priceDisplayMode != BSProductPriceDisplayModeCheckmark) {
            productItem.priceDisplayMode = BSProductPriceDisplayModeCheckmark;
            [self.output presenter:self didUpdateProductItemAtIndex:idx];
        }
        *stop = YES;
    }];
}

-(void) removeProductIdentifier:(NSString*) productID
{
    NSUInteger __block productIndex = NSNotFound;
    [self.productItems enumerateObjectsUsingBlock:^(BSProductItemViewModel * _Nonnull productItem, NSUInteger idx, BOOL * _Nonnull stop) {
        if (![productID isEqual:productItem.productIdentifier]) {
            return;
        }
        productIndex = idx;
        *stop = YES;
    }];
    if (productIndex == NSNotFound) {
        return;
    }
    [self.productItems removeObjectAtIndex:productIndex];
    [self.output presenter:self didDeleteProductItemAtIndex:productIndex];

}

-(void) updateProduct:(SKProduct*) product;
{
    // TODO: strike out the normal in-app purchase is promo product is available

    void(^updateProductViewModel)(BSProductItemViewModel*) = ^(BSProductItemViewModel* viewModel) {
        NSNumberFormatter* priceFormatter = self.productPriceFormatter;
        priceFormatter.locale = product.priceLocale;
        viewModel.productPrice = [priceFormatter stringFromNumber:product.price];
        NSString* productTitle = product.localizedTitle;
        if (productTitle) {
            viewModel.productTitle = productTitle;
        }
        NSString* productDescription = product.localizedDescription;
        if (productDescription) {
            viewModel.productDescription = productDescription;
        }
    };
    NSString* productID = product.productIdentifier;
    BOOL __block productFound = NO;
    [self.productItems enumerateObjectsUsingBlock:^(BSProductItemViewModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (![productID isEqual:obj.productIdentifier]) {
            return;
        }
        updateProductViewModel(obj);
        [self.output presenter:self didUpdateProductItemAtIndex:idx];
        productFound = YES;
        *stop = YES;
    }];
    if (!productFound) {
        BSProductItemViewModel* newModel = [[BSProductItemViewModel alloc] initWithProductIdentifier:product.productIdentifier];
        updateProductViewModel(newModel);
        NSUInteger insertIndex = [self.productItems count];
        [self.productItems addObject:newModel];
        [self.output presenter:self didInsertProductItemAtIndex:insertIndex];
    }
}

// MARK: - Properties

@synthesize productItems = _productItems;

-(NSMutableArray *)productItems
{
    if (!_productItems) {
        _productItems = [NSMutableArray new];
    }
    return _productItems;
}

@synthesize productPriceFormatter = _productPriceFormatter;

-(NSNumberFormatter *)productPriceFormatter
{
    if (!_productPriceFormatter) {
        _productPriceFormatter = [[NSNumberFormatter alloc] init];
        _productPriceFormatter.formatterBehavior = NSNumberFormatterBehavior10_4;
        _productPriceFormatter.numberStyle = NSNumberFormatterCurrencyStyle;
    }
    return _productPriceFormatter;
}

// MARK: - View Model

-(BOOL) statusTimeMarkAlertEnabled
{
    NSUserDefaults* userDefaults = [NSUserDefaults standardUserDefaults];
    return [userDefaults boolForKey:BSSpeechTimerPrefKeyTimeMarkAlert];
}

-(BOOL) statusLiftToFlagEnabled
{
    NSUserDefaults* userDefaults = [NSUserDefaults standardUserDefaults];
    return [userDefaults boolForKey:BSSpeechTimerPrefKeyAlertLiftToFlag];
}

-(NSUInteger)countOfProductItems
{
    return self.productItems.count;
}

-(BSProductItemViewModel *)productItemAtIndex:(NSUInteger)index
{
    return self.productItems[index];
}

// MARK: - Commands

-(void) commandRestoreTransactions
{
#ifndef BETA_VERSION
    [[SKPaymentQueue defaultQueue] restoreCompletedTransactions];
#endif
}

-(void) commandShowTips
{
    [self.analytics recordDisplayTips];
#if TARGET_OS_IPHONE
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:BSAppTipsURLString()]];
#endif

}

-(void) commandShowAppStore
{
    [self.analytics recordDisplayMobileStore];
#if TARGET_OS_IPHONE
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:BSMobileStoreURLString()]];
#endif
}

-(void) commandUpdateTimeMarkAlertEnabled:(BOOL) enabled;
{
    NSUserDefaults* userDefaults = [NSUserDefaults standardUserDefaults];
    [userDefaults setBool:enabled  forKey:BSSpeechTimerPrefKeyTimeMarkAlert];
}

-(void) commandUpdateLiftToFlagEnabled:(BOOL) enabled;
{
    NSUserDefaults* userDefaults = [NSUserDefaults standardUserDefaults];
    [userDefaults setBool:enabled  forKey:BSSpeechTimerPrefKeyAlertLiftToFlag];
}

-(void) commandRefreshProductItems;
{
    NSMutableSet* productIdentifiers = [NSMutableSet setWithObjects:BSSpeechTimerInAppCustomSpeechTypesProductID, nil];
    
    // TODO: make a web call to check BSSpeechTimerInAppCustomSpeechTypesPromotionProductID
    // TODO: refresh all receipts first by calling `BSFMValidateFeature` on all features
#if !(BETA_VERSION)
    [productIdentifiers addObject:BSSpeechTimerInAppCustomSpeechTypesPromotionProductID];
#endif
    SKProductsRequest* request = [[SKProductsRequest alloc] initWithProductIdentifiers:productIdentifiers];
    request.delegate = self;
    [request start];
    #ifndef BETA_VERSION
    for (NSString* productID in productIdentifiers) {
        BSFMValidateFeature(productID,BSFMPurchaseInteractionOptionNone,^(BOOL featureValid) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [self updateProductIdentifier:productID withValidationStatus:featureValid];
            });
        });
    }
    #endif

}

-(void) commandPurchaseProductItemAtIndex:(NSUInteger) index;
{
    BSProductItemViewModel* productItem = [self.productItems objectAtIndex:index];
    NSString* productID = productItem.productIdentifier;
    [self.analytics recordInAppPurchaseAttemptWithProductID:productID];
#ifndef BETA_VERSION
    BSFMValidateFeature(productID,BSFMPurchaseInteractionOptionPurchaseImmediate,^(BOOL featureValid) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.analytics recordInAppPurchaseAttemptWithProductID:productID validated:featureValid];
            if (featureValid) {
                [[BSAdvertisingManager defaultInstance] stopAdvertising];
            }
            [self.output presenter:self didUpdateProductItemAtIndex:index];
        });
    });
#endif
}


// MARK: - Notification Handlers

-(void) featureValidation:(NSNotification*) notification {
    NSDictionary* userInfo = notification.userInfo;
    //BSSpeechTimerInAppCustomSpeechTypesProductID
    NSString* featureID = userInfo[BSFMFeatureIDKey];
    if (![featureID isKindOfClass:[NSString class]]) {
        return;
    }
    BOOL __block found = FALSE;
    [self.productItems enumerateObjectsUsingBlock:^(BSProductItemViewModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if ([featureID isEqual:obj.productIdentifier]) {
            NSNumber* featureEnabled = userInfo[BSFMFeatureEnabledKey];
            if (featureEnabled) {
                if ([featureEnabled boolValue]) {
                    obj.priceDisplayMode = BSProductPriceDisplayModeCheckmark;
                    [self.output presenter:self didUpdateProductItemAtIndex:idx];
                }
            }
            found = false;
            *stop = YES;
        }
    }];
}

// MARK: - SKProductsRequestDelegate

- (void)productsRequest:(SKProductsRequest *)request didReceiveResponse:(SKProductsResponse *)response;
{
    [response.products enumerateObjectsUsingBlock:^(SKProduct * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self updateProduct:obj];
        });
    }];
}


@end

