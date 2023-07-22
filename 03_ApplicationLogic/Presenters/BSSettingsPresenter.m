//
//  BSSettingsPresenter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 10/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//
#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
#else
#import <Cocoa/Cocoa.h>
#endif


#import "SpeechTimerConstants.h"
#import "BSPangaturKeluwihan.h"

#import "BSSettingsPresenter.h"
#import "BSSettingsLogic.h"
#import "BSProductItemViewModel.h"
#import "BSAdvertisingManager.h"
#import "BSProductItemInteractor.h"

@interface BSSettingsPresenter()<BSProductItemInteractorOutput>

@property (nonatomic, strong, readonly) id<BSSettingsLogicAnalytics> analytics;

@property (nonatomic, strong, readonly) NSMutableArray<BSProductItemViewModel*>* productItems;

@property (nonatomic, strong, readonly) NSNumberFormatter* productPriceFormatter;

@property (nonatomic, strong, readonly) BSProductItemInteractor* productItemInteractor;

@end


@implementation BSSettingsPresenter

-(instancetype)initWithAnalytics:(id<BSSettingsLogicAnalytics>)analytics  productItemInteractor:(BSProductItemInteractor*) interactor;
{
    if(self = [super init]) {
        _analytics = analytics;
        _productItemInteractor = interactor;
        interactor.output = self;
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
        if (status && productItem.priceDisplayMode != BSProductItemPriceDisplayModeCheckmark) {
            productItem.priceDisplayMode = BSProductItemPriceDisplayModeCheckmark;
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


-(void) updateProductViewModel:(BSProductItemViewModel*) model
{
    NSString* productID = model.productIdentifier;
    BSProductItemInteractor* interactor = self.productItemInteractor;
    model.priceDisplayMode = [interactor priceDisplayModeForProductItemIdentifier:productID];
    model.productDescription = [interactor descriptionForProductItemIdentifier:productID];
    model.productTitle = [interactor titleForProductItemIdentifier:productID];
    
    NSLocale* priceLocale = nil;
    NSDecimalNumber* price = nil;
    [interactor productItemIdentifier:productID getPriceLocale:&priceLocale getPrice:&price];
    NSNumberFormatter* priceFormatter = self.productPriceFormatter;
    priceFormatter.locale = priceLocale;
    model.productPrice = [priceFormatter stringFromNumber:price];
}


-(NSUInteger) insertProductViewModelWithIdentifier:(NSString*) productItemIdentifier
{
    NSMutableArray<BSProductItemViewModel*>* productItems = self.productItems;
    NSUInteger insertIndex = [productItems count];
    if ([BSSpeechTimerInAppCustomSpeechTypesPromotionProductID isEqual:productItemIdentifier]) {
        // find the  non-promotion product index and insert below it
        NSUInteger __block nonPromoProductIndex = NSNotFound;
        [productItems enumerateObjectsUsingBlock:^(BSProductItemViewModel * _Nonnull productItem, NSUInteger idx, BOOL * _Nonnull stop) {
            if ([BSSpeechTimerInAppCustomSpeechTypesProductID isEqual:productItem.productIdentifier]) {
                nonPromoProductIndex = idx;
                *stop = YES;
            }
        }];
        if (nonPromoProductIndex != NSNotFound) {
            insertIndex = nonPromoProductIndex + 1;
        }
    } else if([BSSpeechTimerInAppCustomSpeechTypesProductID isEqual:productItemIdentifier]) {
        // Find the promotion product and insert above it
        NSUInteger __block promoProductIndex = NSNotFound;
        [productItems enumerateObjectsUsingBlock:^(BSProductItemViewModel * _Nonnull productItem, NSUInteger idx, BOOL * _Nonnull stop) {
            if ([BSSpeechTimerInAppCustomSpeechTypesPromotionProductID isEqual:productItem.productIdentifier]) {
                promoProductIndex = idx;
                *stop = YES;
            }
        }];
        if (promoProductIndex != NSNotFound) {
            insertIndex = promoProductIndex;
        }
    }
    BSProductItemViewModel* productItem = [[BSProductItemViewModel alloc] initWithProductIdentifier:productItemIdentifier];
    [self updateProductViewModel:productItem];
    [productItems insertObject:productItem atIndex:insertIndex];
    return insertIndex;
}

-(void) openSystemBrowserAtURL:(NSURL*) url
{
#if TARGET_OS_IPHONE
    [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
#else
    // TODO: use NSWorkspaceOpenConfiguration to open the browser and activate it.
    [[NSWorkspace sharedWorkspace] openURL:url];
#endif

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
    [self.productItemInteractor restoreTransactions];
}

-(void) commandShowTips
{
    [self.analytics recordDisplayTips];
    [self openSystemBrowserAtURL:[NSURL URLWithString:BSAppTipsURLString()]];

}

-(void) commandShowAppStore
{
    [self.analytics recordDisplayMobileStore];
    [self openSystemBrowserAtURL:[NSURL URLWithString:BSMobileStoreURLString()]];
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
    [self.productItemInteractor refreshProductItems];


}

-(void) commandPurchaseProductItemAtIndex:(NSUInteger) index;
{
    BSProductItemViewModel* productItem = [self.productItems objectAtIndex:index];
    NSString* productID = productItem.productIdentifier;
    [self.analytics recordInAppPurchaseAttemptWithProductID:productID];
    [self.productItemInteractor purchaseProductItemIdentifier:productID purchaseResult:^(BOOL isPurchased) {
        [self.analytics recordInAppPurchaseAttemptWithProductID:productID validated:isPurchased];
    }];
}






// MARK: - BSProductItemInteractorOutput



-(void) productItemInteractor:(BSProductItemInteractor*) interactor didUpdateProductItemIdentifier:(NSString*) productItemIdentifier;
{
    NSMutableArray<BSProductItemViewModel*>* productItems = self.productItems;
    NSUInteger __block itemIndex = NSNotFound;
    BSProductItemViewModel __block* productItem = nil;
    [productItems enumerateObjectsUsingBlock:^(BSProductItemViewModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if ([productItemIdentifier isEqual:obj.productIdentifier]) {
            itemIndex = idx;
            productItem = obj;
            *stop = YES;
        }
    }];
    if (itemIndex != NSNotFound) {
        // already shown in list
        if ([interactor shouldDisplayProductItemIdentifier:productItemIdentifier]) {
            [self updateProductViewModel:productItem];
            [self.output presenter:self didUpdateProductItemAtIndex:itemIndex];
        } else {
            // remove it from display
            [productItems removeObjectAtIndex:itemIndex];
            [self.output presenter:self didDeleteProductItemAtIndex:itemIndex];
        }
    } else {
        // not seen product before
        if ([interactor shouldDisplayProductItemIdentifier:productItemIdentifier]) {
            NSUInteger insertIndex = [self insertProductViewModelWithIdentifier:productItemIdentifier];
            [self.output presenter:self didInsertProductItemAtIndex:insertIndex];
        }
    }
}


@end
