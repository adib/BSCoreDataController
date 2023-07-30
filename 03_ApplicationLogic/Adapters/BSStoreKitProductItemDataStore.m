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

-(NSURLSessionConfiguration*) sessionConfiguration;

@property (nonatomic, readonly) NSURLSession* urlSession;

@end


@implementation BSStoreKitProductItemDataStore

-(NSURLSessionConfiguration*) sessionConfiguration
{
    return [NSURLSessionConfiguration defaultSessionConfiguration];
}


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
            BSFMValidateFeature(productID,BSFMPurchaseInteractionOptionNone, nil, ^(BOOL featureValid) {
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
    BSFMValidateFeature(productIdentifier,BSFMPurchaseInteractionOptionPurchaseImmediate, nil, ^(BOOL featureValid) {
        dispatch_async(dispatch_get_main_queue(), ^{
            resultHandler(featureValid);
        });
    });
}

-(void) restoreTransactions
{
#if !(BETA_VERSION)
    [[SKPaymentQueue defaultQueue] restoreCompletedTransactions];
#endif
}


-(void) fetchValidDisplayDatesOfProductItemIdentifiers:(NSSet<NSString*>*) productIdentifiers completionHandler:(void(^)(NSDictionary<NSString*,NSDate*>* displayDates)) completionHandler;
{
    // TODO: make a web call
    NSURL* productInfoURL = [NSURL URLWithString:@"https://speechtimer.app/resources/download/ProductInfo.plist"];
    NSURLRequestCachePolicy cachePolicy;
    if (@available(iOS 13, macOS 10.15, *)) {
        cachePolicy = NSURLRequestReloadRevalidatingCacheData;
    } else {
        cachePolicy = NSURLRequestReturnCacheDataElseLoad;
    }
    NSMutableURLRequest* request = [NSMutableURLRequest requestWithURL:productInfoURL cachePolicy:cachePolicy timeoutInterval:3];
    request.networkServiceType = NSURLNetworkServiceTypeResponsiveData;
    
    NSURLSessionDataTask* task = [self.urlSession dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        NSMutableDictionary* resultDictionary = [NSMutableDictionary dictionaryWithCapacity:productIdentifiers.count];
        if ([response isKindOfClass:[NSHTTPURLResponse class]]) {
            NSHTTPURLResponse* httpResponse = (NSHTTPURLResponse*) response;
            if (httpResponse.statusCode == 200 && data != nil) {
                NSError* propertyListError = nil;
                id propertyList = [NSPropertyListSerialization propertyListWithData:data options:NSPropertyListImmutable format:nil error:&propertyList];
                if (propertyListError) {
                    DDLogError(@"Failed parsing products: %@",propertyListError);
                }
                if ([propertyList isKindOfClass:[NSDictionary class]]) {
                    NSDictionary* propertyDict = propertyList;
                    NSArray* productsList = propertyDict[@"products"];
                    if ([productsList isKindOfClass:[NSArray class]]) {
                        for (NSDictionary* productEntry in productsList) {
                            if (![productEntry isKindOfClass:[NSDictionary class]]) {
                                continue;
                            }
                            NSString* productIdentifier = productEntry[@"productIdentifier"];
                            NSDate* displayUntilDate = productEntry[@"displayUntilDate"];
                            if ([productIdentifier isKindOfClass:[NSString class]] && [displayUntilDate isKindOfClass:[NSDate class]]) {
                                if ([productIdentifiers containsObject:productIdentifier]) {
                                    resultDictionary[productIdentifier] = displayUntilDate;
                                }
                            }
                        }
                    }
                }
            }
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            completionHandler(resultDictionary);
        });
    }];
    [task resume];
}

// MARK: - Properties

@synthesize urlSession = _urlSession;

-(NSURLSession *)urlSession
{
    if (!_urlSession) {
        _urlSession = [NSURLSession sessionWithConfiguration:[self sessionConfiguration]];
    }
    return _urlSession;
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
