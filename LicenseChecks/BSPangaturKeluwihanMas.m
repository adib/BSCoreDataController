//
//  BSPangaturKeluwihan_MAS.m
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 29-04-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <StoreKit/StoreKit.h>
#import "StoreKitExtras.h"

#if !TARGET_OS_IPHONE
#import "receigen_inapp_first_refresh_osx.h"
#import "receigen_inapp_start_osx.h"
#else
#import "receigen_inapp_first_refresh_ios.h"
#import "receigen_inapp_start_ios.h"
#endif

#import "FoundationAdditions.h"

#if !TARGET_OS_IPHONE
#import "AppKitAdditions.h"
#else
#import "UIKitAdditions.h"
#endif

// TODO: use preprocessor defines to rename the methods to javanese and simply keep the english ones.

// Include the common feature validation functions as part of this one's compilation unit.
#include "BSPangaturKeluwihan.m"



@interface BSFMFeatureManager : NSObject<SKPaymentTransactionObserver,SKProductsRequestDelegate>
@end


DECLARE_SIMPLE_SINGLETON_FOR_CLASS(BSFMFeatureManager)

/**
 Whether the first receipt refresh was completed.
*/
static BOOL BSFMFirstRefreshReceiptCheckDone = NO;


/**
 Returns the dictionary of available products keyed by product ID.
 */
static NSMutableDictionary* BSFMGetAvailableProductByProductID(void);

// request completion block key
// caranipun
// kunci kotak caranipun panyuwunan
// kunci kotak pamungkasan panjalukan
const void* const BSFMRequestCompletionBlockKey = (void*) BSFMGetAvailableProductByProductID;

const void* const BSFMInteractionContextProviderKey = (void*) &BSFMFirstRefreshReceiptCheckDone;


#if !TARGET_OS_IPHONE
static NSString* BSFeatureManagerStashedAppStoreLicenseFileName(void);
#else 


#endif
// ---

static NSMutableDictionary* BSFMGetAvailableProductByProductID(void)
{
    static NSMutableDictionary* dict;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        dict = [NSMutableDictionary new];
    });
    return dict;
}

/**
 Returns the dictionary of request completion blocks keyed by product ID
 */
static NSMutableDictionary* BSFMGetRequestCompletionBlocksByProductID(void)
{
    static NSMutableDictionary* dict;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        dict = [NSMutableDictionary new];
    });
    return dict;
}

/**
 Returns the set of SKProductRequest objects that are in-flight.
 */
static NSMutableSet* BSFMGetPendingProductRequests(void)
{
    static NSMutableSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSMutableSet new];
    });
    return set;
}



/**
 Whether the first receipt refresh was already completed.
 first refresh receipt check done.
 rampung mriksa
 */

//static BOOL BSPK = NO;

void BSFMStartupVerify(NSArray* allOptionalFeatureIdentifiers)
{
    // Mac App Store apps won't launch without a basic license, so just enable it.
    dispatch_queue_t backgroundQueue = BSFMGetBackgroundQueue();
    dispatch_async(backgroundQueue, ^{
        BSFMEnableFeature(BSFMBasicLicenseProductID,YES);
    });
    NSArray* const featureIdentifiers = allOptionalFeatureIdentifiers;
    const dispatch_queue_t lowPriorityQueue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_LOW, 0);
    // run license checking in the background for the benefit of already-licensed users.
    dispatch_async(lowPriorityQueue, ^{
        InAppStartInAppValidateBlock validationBlock = ^(NSString *identifier, BOOL isPresent, NSDictionary *purchaseInfo) {
#ifndef NDEBUG
            if ([BSFMBasicLicenseProductID isEqualToString:identifier]) {
                // basic license shouldn't be here.
                // TODO: randomize crash
            }
#endif
            dispatch_async(backgroundQueue, ^{
                BSFMEnableFeature(identifier,isPresent);
            });
        };
#if TARGET_OS_IPHONE
        //InAppStart_CheckInAppPurchases(featureIdentifiers,validationBlock,[BSFMFeatureManager defaultInstance]);
        InAppStart_CheckInAppPurchases(featureIdentifiers,validationBlock);
#else
        // in OS X, the app just quits with exit code 173 without requesting an App Store refresh.
        InAppStart_CheckInAppPurchases(featureIdentifiers,validationBlock);
#endif
    });
    
    // stash license file if on Mac
#if !TARGET_OS_IPHONE
    dispatch_async(lowPriorityQueue, ^{
        NSURL* appStoreReceiptURL = [[NSBundle mainBundle] appStoreReceiptURL];
        if ([appStoreReceiptURL checkResourceIsReachableAndReturnError:nil]) {
            NSString* receiptPath = [appStoreReceiptURL path];
            NSFileManager* fileManager = [NSFileManager defaultManager];
            NSString* stashedLicenseFileName = BSFeatureManagerStashedAppStoreLicenseFileName();
            
            NSString* receiptsFolder = [stashedLicenseFileName stringByDeletingLastPathComponent];
            NSError* directoryError = nil;
            if(![fileManager createDirectoryAtPath:receiptsFolder withIntermediateDirectories:YES attributes:nil error:&directoryError]) {
                return;
            }
            
            if([fileManager fileExistsAtPath:stashedLicenseFileName]) {
                NSError* fileError = nil;
                [fileManager removeItemAtPath:stashedLicenseFileName error:&fileError];
                if(fileError) {
                }
            }
            
            NSError* fileError = nil;
            if(![fileManager copyItemAtPath:receiptPath toPath:stashedLicenseFileName error:&fileError]) {
            }
        }
    });
#endif // !TARGET_OS_IPHONE
}

void BSFMValidateFeature(NSString* featureID,BSFMPurchaseInteractionOption interactionOption,id<BSFMUserInteractionContextProvider> contextProvider,  void(^completionHandler)(BOOL enabled) )
{    
    BSFMFeatureManager* featureManager = [BSFMFeatureManager defaultInstance];
    const dispatch_queue_t backgroundQueue = BSFMGetBackgroundQueue();
    
    
    dispatch_async(backgroundQueue, ^{
        NSMutableSet* enabledFeatures = BSFMGetEnabledFeatures();
#if TARGET_OS_IOS && TARGET_OS_SIMULATOR
//        DDLogVerbose(@"Force enabling feature \"%@\" due to no support for in-app purchases in the simulator.",featureID);
//        [enabledFeatures addObject:featureID];
#endif
        if([enabledFeatures containsObject:featureID]) {
            // already enabled
            if(completionHandler) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    completionHandler(YES);
                });
            }
            return;
        }
        // run validation
        NSMutableDictionary* availableProductsByProductID = BSFMGetAvailableProductByProductID();
        
        void(^addCompletionHandler)(SKProduct*) = ^(SKProduct* product) {
            if (!completionHandler) {
                return;
            }
            NSMutableDictionary* completionBlockByProductID = BSFMGetRequestCompletionBlocksByProductID();
            
            NSString* productID = product.productIdentifier;
            NSMutableArray* completionHandlers = completionBlockByProductID[productID];
            if (!completionHandlers) {
                completionHandlers = [NSMutableArray new];
                completionBlockByProductID[productID] = completionHandlers;
            }
            [completionHandlers addObject:completionHandler];
        };
        
        void (^purchaseProduct)(SKProduct*) = ^(SKProduct* product) {
            dispatch_async(backgroundQueue, ^{
                addCompletionHandler(product);
                SKPayment* payment = [SKPayment paymentWithProduct:product];
                [[SKPaymentQueue defaultQueue] addPayment:payment];
            });
        };
        void (^restorePurchase)(SKProduct*) = ^(SKProduct* product) {
            dispatch_async(backgroundQueue, ^{
                addCompletionHandler(product);
                [[SKPaymentQueue defaultQueue] restoreCompletedTransactions];
            });
        };
        
        
        void (^requestCompletionBlock)(void) = ^{
            SKProduct* product = availableProductsByProductID[featureID];
            NSString* buyButtonTitle = NSLocalizedString(@"Buy", @"Purchase Alert");
            NSString* restorePurchaseButtonTitle = NSLocalizedString(@"Restore Purchases", @"Purchase Alert");
            NSString* cancelButtonTitle = NSLocalizedString(@"Maybe Later", @"Purchase Alert");
            
            if (product) {
                // TODO: add help anchors to the alert messages. This also mean writing help files and mapping help anchors to product IDs.
                if ([SKPaymentQueue canMakePayments]) {
                    if (interactionOption == BSFMPurchaseInteractionOptionPurchaseImmediate) {
                        purchaseProduct(product);
                    } else {
                        NSString* messageText = [NSString stringWithFormat:NSLocalizedString(@"Activate %@ for %@?",@"Purchase Alert"),product.localizedTitle,product.localizedPrice];
#if !TARGET_OS_IPHONE
                        dispatch_async(dispatch_get_main_queue(), ^{
                            NSAlert* alert = [NSAlert new];
                            alert.alertStyle = NSAlertStyleInformational;
                            alert.messageText = messageText;
                            alert.informativeText = product.localizedDescription;
                            [alert addButtonWithTitle:buyButtonTitle];
                            [alert addButtonWithTitle:restorePurchaseButtonTitle];
                            [alert addButtonWithTitle:cancelButtonTitle];
                            switch ([alert runModal]) {
                                case NSAlertFirstButtonReturn:
                                    purchaseProduct(product);
                                    break;
                                case NSAlertSecondButtonReturn:
                                    restorePurchase(product);
                                    break;
                                default:
                                    if (completionHandler) {
                                        completionHandler(NO);
                                    }
                                    break;
                            }
                        });
#else
                        dispatch_async(dispatch_get_main_queue(), ^{
                            UIWindow __block* alertWindow;
                            if (@available(iOS 13.0, *)) {
                                UIWindowScene* windowScene = [contextProvider sceneInvokingFeatureValidation];
                                alertWindow = BSNewAlertWindow(windowScene);
                            } else {
                                alertWindow = BSNewAlertWindow_old();
                            }
                            dispatch_block_t alertCleanup = ^{
                                alertWindow.hidden = YES;
                                alertWindow = nil;
                            };
                            
                            UIAlertController* alertCtrl = [UIAlertController alertControllerWithTitle:messageText message:[NSString stringWithFormat:@"%@",product.localizedDescription] preferredStyle:UIAlertControllerStyleAlert];
                            // cancel
                            [alertCtrl addAction:[UIAlertAction actionWithTitle:cancelButtonTitle style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
                                if (completionHandler) {
                                    completionHandler(NO);
                                }
                                dispatch_async(dispatch_get_main_queue(), alertCleanup);
                            }]];
                            // buy
                            [alertCtrl addAction:[UIAlertAction actionWithTitle:buyButtonTitle style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                                purchaseProduct(product);
                                dispatch_async(dispatch_get_main_queue(), alertCleanup);
                            }]];
                            // restore
                            [alertCtrl addAction:[UIAlertAction actionWithTitle:restorePurchaseButtonTitle style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                                restorePurchase(product);
                                dispatch_async(dispatch_get_main_queue(), alertCleanup);
                            }]];
                            
                            [alertWindow makeKeyAndVisible];
                            [alertWindow.rootViewController presentViewController:alertCtrl animated:YES completion:nil];
                        });
#endif
                    }
                } else {
                    NSString* messageText = NSLocalizedString(@"Activate Feature",@"Purchase Alert");
                    NSString* informativeText = [NSString stringWithFormat:NSLocalizedString(@"Feature %@ requires activation but currently you are not able make purchases from this device. Would you like to try restoring previous purchases?", @"Purchase alert"),product.localizedTitle];
                    dispatch_async(dispatch_get_main_queue(), ^{

#if !TARGET_OS_IPHONE
                        NSAlert* alert = [NSAlert new];
                        alert.alertStyle = NSAlertStyleInformational;
                        alert.messageText = messageText;
                        alert.informativeText = informativeText;
                        [alert addButtonWithTitle:cancelButtonTitle];
                        switch ([alert runModal]) {
                            case NSAlertFirstButtonReturn:
                                restorePurchase(product);
                                break;
                            default:
                                if (completionHandler) {
                                    completionHandler(NO);
                                };
                        }
#else
                        UIWindow __block* alertWindow;
                        if (@available(iOS 13.0, *)) {
                            UIWindowScene* windowScene = [contextProvider sceneInvokingFeatureValidation];
                            alertWindow = BSNewAlertWindow(windowScene);
                        } else {
                            alertWindow = BSNewAlertWindow_old();
                        }

                        dispatch_block_t alertCleanup = ^{
                            alertWindow.hidden = YES;
                            alertWindow = nil;
                        };
                        
                        UIAlertController* alertCtrl = [UIAlertController alertControllerWithTitle:messageText message:informativeText preferredStyle:UIAlertControllerStyleAlert];
                        // cancel
                        [alertCtrl addAction:[UIAlertAction actionWithTitle:cancelButtonTitle style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
                            if (completionHandler) {
                                completionHandler(NO);
                            }
                            dispatch_async(dispatch_get_main_queue(), alertCleanup);
                        }]];
                        // restore
                        [alertCtrl addAction:[UIAlertAction actionWithTitle:restorePurchaseButtonTitle style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                            restorePurchase(product);
                            dispatch_async(dispatch_get_main_queue(), alertCleanup);
                        }]];
                        
                        [alertWindow makeKeyAndVisible];
                        [alertWindow.rootViewController presentViewController:alertCtrl animated:YES completion:nil];
#endif
                    });
                }
            } else {
                NSString* messageText = NSLocalizedString(@"Optional feature requires purchase",@"Purchase Alert");
                NSString* informativeText = NSLocalizedString(@"This feature requires an in-app purchase but the App Store could not be contacted at this time.", @"Purchase Alert");

#if !TARGET_OS_IPHONE
                dispatch_async(dispatch_get_main_queue(), ^{
                    NSAlert* alert = [NSAlert new];
                    alert.alertStyle = NSAlertStyleWarning;
                    alert.messageText = messageText;
                    alert.informativeText = informativeText;
                    [alert addButtonWithTitle:cancelButtonTitle];

                    [alert runModal];
                    completionHandler(NO);
                });
#else
                dispatch_async(dispatch_get_main_queue(), ^{
                    // TODO: test iOS case
                    
                    UIWindow __block* alertWindow;
                    if (@available(iOS 13.0, *)) {
                        UIWindowScene* windowScene = [contextProvider sceneInvokingFeatureValidation];
                        alertWindow = BSNewAlertWindow(windowScene);
                    } else {
                        alertWindow = BSNewAlertWindow_old();
                    }

                    dispatch_block_t alertCleanup = ^{
                        alertWindow.hidden = YES;
                        alertWindow = nil;
                    };
                    
                    UIAlertController* alertCtrl = [UIAlertController alertControllerWithTitle:messageText message:informativeText preferredStyle:UIAlertControllerStyleAlert];
                    // cancel
                    [alertCtrl addAction:[UIAlertAction actionWithTitle:cancelButtonTitle style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
                        if (completionHandler) {
                            completionHandler(NO);
                        }
                        dispatch_async(dispatch_get_main_queue(), alertCleanup);
                    }]];
                    
                    [alertWindow makeKeyAndVisible];
                    [alertWindow.rootViewController presentViewController:alertCtrl animated:YES completion:nil];
                    
                });
#endif
            }
        };
        
        SKProduct* product = availableProductsByProductID[featureID];
        if (!product) {
            SKProductsRequest* request = [[SKProductsRequest alloc] initWithProductIdentifiers:[NSSet setWithObject:featureID]];
            request.delegate = featureManager;
            switch (interactionOption) {
                case BSFMPurchaseInteractionOptionNone:
                    if (completionHandler) {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            completionHandler(NO);
                        });
                    }
                    break;
                case BSFMPurchaseInteractionOptionPromptToPurchase:
                    objc_setAssociatedObject(request, BSFMRequestCompletionBlockKey, requestCompletionBlock, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                    objc_setAssociatedObject(request, BSFMInteractionContextProviderKey, contextProvider, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                    break;
                case BSFMPurchaseInteractionOptionPurchaseImmediate:
                    objc_setAssociatedObject(request, BSFMRequestCompletionBlockKey, requestCompletionBlock, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                    objc_setAssociatedObject(request, BSFMInteractionContextProviderKey, contextProvider, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                    break;
                default:
                    break;
            }
            [BSFMGetPendingProductRequests() addObject:request];
            [request start];
        } else {
            if (interactionOption != BSFMPurchaseInteractionOptionNone) {
                requestCompletionBlock();
            } else {
                if(completionHandler) {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        completionHandler(NO);
                    });
                }
            }
        }
    });
}


// needed for App Store delegate

@implementation BSFMFeatureManager

-(id)init
{
    if (self = [super init]) {
        [[SKPaymentQueue defaultQueue] addTransactionObserver:self];
    }
    return self;
}

-(void)dealloc
{
    [[SKPaymentQueue defaultQueue] removeTransactionObserver:self];
}


-(void) postPaymentQueueRestoreCompletedTransactions
{
    dispatch_async(BSFMGetBackgroundQueue(), ^{
        // flush the queue of completion blocks in case the restore didn't generate any transaction updates.
        NSSet* enabledFeatures = BSFMGetEnabledFeatures();
        NSMutableDictionary* completionBlocksByProductID = BSFMGetRequestCompletionBlocksByProductID();
        [completionBlocksByProductID enumerateKeysAndObjectsUsingBlock:^(NSString* productID, NSArray* completionBlocks, BOOL *stop) {
            BOOL valid = [enabledFeatures containsObject:productID];
            for (void (^completionBlock)(BOOL) in completionBlocks) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    completionBlock(valid);
                });
            }
        }];
        [completionBlocksByProductID removeAllObjects];
    });
}

#pragma mark SKPaymentTransactionObserver

- (void)paymentQueue:(SKPaymentQueue *)queue updatedTransactions:(NSArray *)transactions
{
    // this may be called in a background thread.
    DDLogDebug(@"Updated transactions: %@",transactions);
    NSMutableDictionary* completionStatus = [NSMutableDictionary dictionaryWithCapacity:transactions.count];
    for (SKPaymentTransaction* transaction in transactions) {
        NSString* productID = nil;
        switch (transaction.transactionState) {
            case SKPaymentTransactionStateRestored:
                productID = transaction.originalTransaction.payment.productIdentifier;
                if (productID) {
                    DDLogDebug(@"Restored: %@",productID);
                    completionStatus[productID] = @YES;
                    [queue finishTransaction:transaction];
                }
                break;
            case SKPaymentTransactionStatePurchased:
                productID = transaction.payment.productIdentifier;
                if (productID) {
                    DDLogDebug(@"Purchased: %@",productID);
                    completionStatus[productID] = @YES;
                    [queue finishTransaction:transaction];
                }
                break;
            case SKPaymentTransactionStateFailed: {
                productID = transaction.payment.productIdentifier;
                DDLogWarn(@"Transaction Failed – product ID: %@",productID);
                if (productID) {
                    NSError* error = transaction.error;
                    completionStatus[productID] = error ? error : @NO;
                    [queue finishTransaction:transaction];
                }
            }
                break;
            case SKPaymentTransactionStatePurchasing:
                DDLogDebug(@"Purchasing...");
                break;
            case SKPaymentTransactionStateDeferred:
                DDLogDebug(@"Deferred...");
                break;
        }
    }
    
    if (completionStatus.count > 0) {
        const dispatch_queue_t backgroundQueue = BSFMGetBackgroundQueue();
        dispatch_async(backgroundQueue, ^{
            NSMutableSet* enabledFeatures = BSFMGetEnabledFeatures();
            void (^runCompletionBlock)(NSString*,BOOL) = ^(NSString* productID,BOOL valid) {
                NSMutableDictionary* requestCompletionBlocksByProductID = BSFMGetRequestCompletionBlocksByProductID();
                NSMutableArray* completionBlocks = requestCompletionBlocksByProductID[productID];
                if (completionBlocks) {
                    DDLogDebug(@"Running %d completion blocks for product ID %@",(int)completionBlocks.count,productID);
                    for (void (^completionBlock)(BOOL) in completionBlocks) {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            completionBlock(valid);
                        });
                    }
                    
                    [requestCompletionBlocksByProductID removeObjectForKey:productID];
                }
                BSFMEnableFeature(productID,valid);
            };
            [completionStatus enumerateKeysAndObjectsUsingBlock:^(NSString* productID, id status, BOOL *stop) {
                BOOL featureValid = NO;
                if ([status isKindOfClass:[NSNumber class]]) {
                    featureValid = [status boolValue];
                    if (featureValid) {
                        [enabledFeatures addObject:productID];
                    }
                    runCompletionBlock(productID,featureValid);
                } else if([status isKindOfClass:[NSError class]]) {
                    NSString* alertMessage = NSLocalizedString(@"Transaction failed", @"Purchase Alert");
                    NSString* cancelButtonTitle = NSLocalizedString(@"Cancel Purchase", @"Purchase Alert");
                    
                    NSError* error = status;
                    SKProduct* product = BSFMGetAvailableProductByProductID()[productID];
                    dispatch_async(dispatch_get_main_queue(), ^{
                        NSString* informativeText = product ?
                        [NSString stringWithFormat:NSLocalizedString(@"Failed to enable %@.\nError is: %@", @"Purchase Alert"),product.localizedTitle,error.localizedDescription] :
                        [NSString stringWithFormat:NSLocalizedString(@"Failed to enable product with error: %@", @"Purchase Alert"),error.localizedDescription];
#if !TARGET_OS_IPHONE
                        NSAlert* alert = [NSAlert new];
                        alert.alertStyle = NSAlertStyleCritical;
                        alert.messageText = alertMessage;
                        alert.informativeText = informativeText;
                        [alert addButtonWithTitle:cancelButtonTitle];
                        [alert runModal];
                        dispatch_async(backgroundQueue, ^{
                            runCompletionBlock(productID,NO);
                        });
#else
                        
                        UIWindow __block* alertWindow;
                        if (@available(iOS 13.0, *)) {
                            alertWindow = BSNewAlertWindow(nil);
                        } else {
                            alertWindow = BSNewAlertWindow_old();
                        }

                        dispatch_block_t alertCleanup = ^{
                            alertWindow.hidden = YES;
                            alertWindow = nil;
                        };
                        
                        UIAlertController* alertCtrl = [UIAlertController alertControllerWithTitle:alertMessage message:informativeText preferredStyle:UIAlertControllerStyleAlert];
                        // cancel
                        [alertCtrl addAction:[UIAlertAction actionWithTitle:cancelButtonTitle style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
                            dispatch_async(backgroundQueue, ^{
                                runCompletionBlock(productID,NO);
                            });
                            dispatch_async(dispatch_get_main_queue(), alertCleanup);
                        }]];
                        
                        [alertWindow makeKeyAndVisible];
                        [alertWindow.rootViewController presentViewController:alertCtrl animated:YES completion:nil];
#endif
                    }); // dispatch_async
                }
            }];
            // any leftovers will be handled paymentQueueRestoreCompletedTransactionsFinished
        });
    }
}

- (void)paymentQueueRestoreCompletedTransactionsFinished:(SKPaymentQueue *)queue
{
    DDLogDebug(@"Restore transactions finshed: %@",queue);
    [self postPaymentQueueRestoreCompletedTransactions];
}

- (void)paymentQueue:(SKPaymentQueue *)paymentQueue restoreCompletedTransactionsFailedWithError:(NSError *)error
{
    DDLogDebug(@"Restore failed: %@",error);
    NSString* messageText = NSLocalizedString(@"Failed to restore purchases", @"Purchase Alert");
    NSString* cancelButtonText = NSLocalizedString(@"Don't Restore Purchases",@"Purchase Alert");
    NSString* retryButtonText = NSLocalizedString(@"Try Again", @"Purchase Alert");
    NSString* informativeText = [NSString stringWithFormat:NSLocalizedString(@"App Store failed to restored transactions with error: %@", @"Purchase Alert"),error.localizedDescription];
    dispatch_async(dispatch_get_main_queue(), ^{
#if !TARGET_OS_IPHONE
        NSAlert* alert = [NSAlert new];
        alert.alertStyle = NSAlertStyleCritical;
        alert.messageText = messageText;
        alert.informativeText = informativeText;
        [alert addButtonWithTitle:cancelButtonText];
        [alert addButtonWithTitle:retryButtonText];
        switch ([alert runModal]) {
            case NSAlertSecondButtonReturn:
                [paymentQueue restoreCompletedTransactions];
                break;
            default:
                [self postPaymentQueueRestoreCompletedTransactions];
        }
#else
        UIWindow __block* alertWindow;
        if (@available(iOS 13.0, *)) {
            alertWindow = BSNewAlertWindow(nil);
        } else {
            alertWindow = BSNewAlertWindow_old();
        }
        dispatch_block_t alertCleanup = ^{
            alertWindow.hidden = YES;
            alertWindow = nil;
        };
        
        UIAlertController* alertCtrl = [UIAlertController alertControllerWithTitle:messageText message:informativeText preferredStyle:UIAlertControllerStyleAlert];
        // cancel
        [alertCtrl addAction:[UIAlertAction actionWithTitle:cancelButtonText style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
            [self postPaymentQueueRestoreCompletedTransactions];
            dispatch_async(dispatch_get_main_queue(), alertCleanup);
        }]];
        // retry
        [alertCtrl addAction:[UIAlertAction actionWithTitle:retryButtonText style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [paymentQueue restoreCompletedTransactions];
            dispatch_async(dispatch_get_main_queue(), alertCleanup);
        }]];
        
        [alertWindow makeKeyAndVisible];
        [alertWindow.rootViewController presentViewController:alertCtrl animated:YES completion:nil];
#endif
    });

}

#pragma mark SKProductsRequestDelegate


-(void)productsRequest:(SKProductsRequest *)request didReceiveResponse:(SKProductsResponse *)response
{
    DDLogDebug(@" products count: %d invalid products count: %d",(int)response.products.count,(int)response.invalidProductIdentifiers.count);
    
    NSArray* products = [response.products copy];
    dispatch_async(BSFMGetBackgroundQueue(), ^{
        NSMutableDictionary* availableProductsByProductID = BSFMGetAvailableProductByProductID();
        for (SKProduct* product in products) {
            DDLogDebug(@"product response: %@",product.productIdentifier);
            availableProductsByProductID[product.productIdentifier] = product;
        }
    });
}

- (void)requestDidFinish:(SKRequest *)request
{
    const dispatch_queue_t backgroundQueue = BSFMGetBackgroundQueue();
    
    void(^completionBlock)(void) = objc_getAssociatedObject(request, BSFMRequestCompletionBlockKey);
    objc_setAssociatedObject(request, BSFMRequestCompletionBlockKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    dispatch_async(backgroundQueue, ^{
        NSMutableSet* pendingProductRequests = BSFMGetPendingProductRequests();
        [pendingProductRequests removeObject:request];
        if (completionBlock) {
            completionBlock();
        }
        if (!BSFMFirstRefreshReceiptCheckDone) {
            NSURL* appStoreURL = [[NSBundle mainBundle] appStoreReceiptURL];
            if ([appStoreURL checkResourceIsReachableAndReturnError:nil]) {
                NSArray* productIDs = [BSFMGetAvailableProductByProductID() allKeys];
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_LOW, 0), ^{
                    InAppFirstRefresh_CheckInAppPurchases(productIDs,^(NSString *identifier, BOOL isPresent, NSDictionary *purchaseInfo) {
                        dispatch_async(backgroundQueue, ^{
                            DDLogDebug(@"identifier: %@ isPresent: %d purchaseInfo: %@",identifier,isPresent,purchaseInfo);
                            BSFMEnableFeature(identifier,isPresent);
                        });
                    });
                });
                BSFMFirstRefreshReceiptCheckDone = YES;
            }
        }
        objc_setAssociatedObject(request, BSFMInteractionContextProviderKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    });
}

- (void)request:(SKRequest *)request didFailWithError:(NSError *)error
{
    DDLogDebug(@"Request %@ failed: %@",request,error);
    void(^completionBlock)(void) = objc_getAssociatedObject(request, BSFMRequestCompletionBlockKey);
    objc_setAssociatedObject(request, BSFMRequestCompletionBlockKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    dispatch_async(BSFMGetBackgroundQueue(), ^{
        if (completionBlock) {
            completionBlock();
        }
        [BSFMGetPendingProductRequests() removeObject:request];
    });
}

@end



#if !TARGET_OS_IPHONE
static NSString* BSFeatureManagerStashedAppStoreLicenseFileName(void)
{
    NSBundle* const mainBundle = [NSBundle mainBundle];
	NSDictionary* const infoDictionary = [mainBundle infoDictionary];
    NSString* const appName = [infoDictionary objectForKey:@"CFBundleName"];
    
    NSString* appSupportFolder = [NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, YES) lastObject];
    NSString* receiptsFolder = [[appSupportFolder stringByAppendingPathComponent:appName] stringByAppendingPathComponent:BSAppStoreReceiptsFolderName];
    
    
    // ---
    // http://stackoverflow.com/questions/5868567/unique-identifier-of-a-mac
    io_service_t    platformExpert = IOServiceGetMatchingService(kIOMasterPortDefault,IOServiceMatching("IOPlatformExpertDevice"));
    CFStringRef serialNumberAsCFString = NULL;
    if (platformExpert) {
        serialNumberAsCFString = IORegistryEntryCreateCFProperty(platformExpert,
                                                                 CFSTR(kIOPlatformSerialNumberKey),
                                                                 kCFAllocatorDefault, 0);
        IOObjectRelease(platformExpert);
    }
    
    NSString *serialNumberAsNSString = nil;
    if (serialNumberAsCFString) {
        serialNumberAsNSString = [NSString stringWithString:(__bridge NSString *)serialNumberAsCFString];
        CFRelease(serialNumberAsCFString);
    }
    
    if (!serialNumberAsNSString) {
        NSHost* host = [NSHost currentHost];
        serialNumberAsNSString = [[host name] copy];
    }
    if (serialNumberAsNSString.length == 0) {
        serialNumberAsNSString = @"(unknown)";
    }
    
    // ---
    NSString* stashedLicenseBaseName = serialNumberAsNSString;
    
    NSString* stashedLicenseFileName = [receiptsFolder stringByAppendingPathComponent:stashedLicenseBaseName];
    return stashedLicenseFileName;
}
#endif

SYNTHESIZE_SIMPLE_SINGLETON_FOR_CLASS(BSFMFeatureManager)
