//
//  BSStoreKitProductItemDataStore.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 16/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <objc/runtime.h>
#import "BSStoreKitProductItemDataStore.h"
#import "BSPangaturKeluwihan.h"


const char* const ProductReceiverHandler = "BSStoreKitProductItemDataStore.receiver";

@interface BSStoreKitProductItemDataStore()<SKProductsRequestDelegate>

@end


@implementation BSStoreKitProductItemDataStore

-(void) refreshProductItemsWithIdentifiers:(NSSet<NSString*>*) productIdentifiers completionHandler:(BSProductItemResultReceiver) receiver;
{
    SKProductsRequest* request = [[SKProductsRequest alloc] initWithProductIdentifiers:productIdentifiers];
    objc_setAssociatedObject(request, ProductReceiverHandler, receiver, OBJC_ASSOCIATION_RETAIN);
    request.delegate = self;
    [request start];
}


-(void) validatePurchaseOfProductItemsWithIdentifiers:(NSSet<NSString*>*) productIdentifiers validationReceiver:(void(^)(NSSet<NSString*>* purchasedProducts, NSSet<NSString*>* unPurchasedProducts)) resultHandler;
{
    
    int __block pendingCallbackCount = 0;
    NSMutableSet* purchasedProducts = [NSMutableSet new];
    NSMutableSet* unPurchasedProducts = [NSMutableSet new];
    dispatch_queue_t serialQueue = dispatch_queue_create("purchase-validation-sync", DISPATCH_QUEUE_SERIAL);
    for (NSString* productID in productIdentifiers) {
        dispatch_async(serialQueue, ^{
            pendingCallbackCount++;
            BSFMValidateFeature(productID,BSFMPurchaseInteractionOptionNone,^(BOOL featureValid) {
                dispatch_async(serialQueue, ^{
                    pendingCallbackCount--;
                    if (featureValid) {
                        [purchasedProducts addObject:productID];
                    } else {
                        [unPurchasedProducts addObject:productID];
                    }
                    if (pendingCallbackCount == 0) {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            resultHandler(purchasedProducts, unPurchasedProducts);
                        });
                    }
                });
            });
        });
    }
}

-(void) purchaseProductItemIdentifier:(NSString*) productIdentifier purchaseResult:(void(^)(BOOL isPyrch)) resultHandler;
{
    BSFMValidateFeature(productIdentifier,BSFMPurchaseInteractionOptionPurchaseImmediate,^(BOOL featureValid) {
        dispatch_async(dispatch_get_main_queue(), ^{
            resultHandler(featureValid);
        });
    });
}


// MARK: - SKProductsRequestDelegate

- (void)productsRequest:(SKProductsRequest *)request didReceiveResponse:(SKProductsResponse *)response;
{
    BSProductItemResultReceiver handler = objc_getAssociatedObject(request, ProductReceiverHandler);
    objc_setAssociatedObject(request, ProductReceiverHandler, nil, OBJC_ASSOCIATION_RETAIN);
    NSArray* validProducts = response.products;
    dispatch_async(dispatch_get_main_queue(), ^{
        handler(validProducts);
    });
}

@end
