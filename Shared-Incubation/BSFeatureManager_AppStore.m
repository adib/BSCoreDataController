//
//  BSFeatureManager_MAS.m
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 24-05-13.
//  Copyright (c) 2013 Basil Salad Software. All rights reserved.
//

#if !TARGET_OS_IPHONE
#import "inapp_osx.h"
#else
#import "inapp_ios.h"
#endif

#import <objc/runtime.h>
#import <StoreKit/StoreKit.h>



#import "FoundationAdditionsMacros.h"
#import "FoundationAdditions.h"
#import "StoreKitExtras.h"

#import "BSFeatureManager_AppStore.h"
#import "BSFeatureManager_Private.h"

#if TARGET_OS_IPHONE
#import "BSAlertViewDelegateBlock.h"
#endif

#if !TARGET_OS_IPHONE
NSString* BSFeatureManagerStashedAppStoreLicenseFileName();
#endif

// for attaching blocks to in-app purchase requests.
const char* const BSRequestCompletionBlockKey = "BSRequestCompletionBlockKey";

// ---
@interface BSFeatureManager_AppStore () <SKPaymentTransactionObserver,SKProductsRequestDelegate>


@property (nonatomic,readonly) NSMutableDictionary* availableProductsByProductID;

// Apparently in-flight SKProductsRequest need to be retained.
// http://stackoverflow.com/a/9943684/199360
@property (nonatomic,readonly) NSMutableSet* pendingProductsRequests;

@end
// ---

@implementation BSFeatureManager_AppStore {
    NSMutableDictionary* _completionBlocksByProductID;
}

-(id)init
{
    if(self = [super init]) {
        [[SKPaymentQueue defaultQueue] addTransactionObserver:self];
    }
    return self;
}

-(void)dealloc
{
    [[SKPaymentQueue defaultQueue] removeTransactionObserver:self];
}

#pragma mark BSFeatureManager

-(void)restorePurchases
{
    [[SKPaymentQueue defaultQueue] restoreCompletedTransactions];
}

-(BOOL)hasOptionalFeatures
{
    return YES;
}

-(void)startupVerifyStart
{
    const dispatch_queue_t backgroundQueue = self.backgroundQueue;

    [super startupVerifyStart];
#ifdef BETA_VERSION
    // beta check
    [self startupVerifyDone];
#else

    // tODO: refactor this to not require synchronization
    NSArray* featureIdentifiers = self.allOptionalFeatureIdentifiers;
    // run license checking in the background for the benefit of already-licensed users.
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_LOW, 0), ^{
        int __block pendingCallback = (int) featureIdentifiers.count;
        NSMutableSet* validatedFeatures = [NSMutableSet setWithCapacity:featureIdentifiers.count];
        void (^checkCompletion)() = ^{
            if (pendingCallback > 0) {
                return;
            }
            // all done.
            if (validatedFeatures.count > 0) {
                dispatch_async(backgroundQueue, ^{
                    [self.enabledFeatures unionSet:validatedFeatures];
                });
            }
            
            // stash license file if on Mac
#if !TARGET_OS_IPHONE
            NSBundle* mainBundle = [NSBundle mainBundle];
            NSString* executablePath = [mainBundle executablePath];
            NSString* executableDir = [executablePath stringByDeletingLastPathComponent];
            NSString* contentsDir = [executableDir stringByDeletingLastPathComponent];
            NSString* receiptPath = [contentsDir stringByAppendingPathComponent:@"_MASReceipt/receipt"];
            
            NSFileManager* fileManager = [NSFileManager defaultManager];
            NSString* stashedLicenseFileName = BSFeatureManagerStashedAppStoreLicenseFileName();
            
            NSString* receiptsFolder = [stashedLicenseFileName stringByDeletingLastPathComponent];
            NSError* directoryError = nil;
            if(![fileManager createDirectoryAtPath:receiptsFolder withIntermediateDirectories:YES attributes:nil error:&directoryError]) {
                BSErrorLog(@"Could not create receipts folder \"%@\" error is %@", receiptsFolder,directoryError);
                return;
            }
            
            if([fileManager fileExistsAtPath:stashedLicenseFileName]) {
                NSError* fileError = nil;
                [fileManager removeItemAtPath:stashedLicenseFileName error:&fileError];
                if(fileError) {
                    BSErrorLog(@"Error removing file \"%@\" error is %@",stashedLicenseFileName,fileError);
                }
            }
            
            NSError* fileError = nil;
            if(![fileManager copyItemAtPath:receiptPath toPath:stashedLicenseFileName error:&fileError]) {
                BSErrorLog(@"Error copying file \"%@\" to  \"%@\" error is %@",receiptPath,stashedLicenseFileName,fileError);
            }
#endif // !TARGET_OS_IPHONE
            
        };
        Inapp_CheckInAppPurchases(featureIdentifiers,^(NSString *identifier, BOOL isPresent, NSDictionary *purchaseInfo) {
            BSDebugLog(@"identifier: %@ isPresent: %d purchaseInfo: %@",identifier,isPresent,purchaseInfo);
            pendingCallback--;
            if (isPresent) {
                [validatedFeatures addObject:identifier];
            }
            checkCompletion();
        },^(NSDictionary *receipt_dict, BOOL validationResult) {
            BSDebugLog(@"validationResult: %@ receipt: %@",@(validationResult), receipt_dict);
            if (!validationResult) {
                // validation failed – ask app store to refresh requests.
                SKProductsRequest* productsRequest = [[SKProductsRequest alloc] initWithProductIdentifiers:[NSSet setWithArray:featureIdentifiers]];
                productsRequest.delegate = self;
                dispatch_async(backgroundQueue, ^{
                    [self.pendingProductsRequests addObject:productsRequest];
                });
                [productsRequest start];
            }
            // then return
            pendingCallback = 0;
            checkCompletion();
        });
        checkCompletion();
    });
#endif // ifndef BETA_VERSION
}


-(void) validateFeature:(NSString*) featureID purchaseInteractionOption:(BSPurchaseInteractionOption) interactionOption completionHandler:(void(^)(BOOL featureValid))  completionHandler
{
    BSDebugLog(@"Validating feature: %@",featureID);
    //    [self startupVerifyWait];
    
    const dispatch_queue_t backgroundQueue = self.backgroundQueue;

    dispatch_async(backgroundQueue, ^{
        if([self.enabledFeatures containsObject:featureID]) {
            // already enabled
            if(completionHandler) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    completionHandler(YES);
                });
            }
            return;
        }
        // run validation
        NSMutableDictionary* availableProductsByProductID = self.availableProductsByProductID;

        void(^addCompletionHandler)(SKProduct*) = ^(SKProduct* product) {
            if (!completionHandler) {
                return;
            }
            NSMutableDictionary* completionBlockByProductID = _completionBlocksByProductID;
            if (!completionBlockByProductID) {
                _completionBlocksByProductID = completionBlockByProductID = [NSMutableDictionary new];
            }
            NSString* productID = product.productIdentifier;
            NSMutableArray* completionHandlers = completionBlockByProductID[productID];
            if (!completionHandlers) {
                completionHandlers = [NSMutableArray new];
                completionBlockByProductID[productID] = completionHandlers;
            }
            [completionHandlers addObject:completionHandler];
        };
        
        void (^purchaseProduct)() = ^(SKProduct* product) {
            dispatch_async(backgroundQueue, ^{
                addCompletionHandler(product);
                SKPayment* payment = [SKPayment paymentWithProduct:product];
                [[SKPaymentQueue defaultQueue] addPayment:payment];
            });
        };
        void (^restorePurchase)() = ^(SKProduct* product) {
            dispatch_async(backgroundQueue, ^{
                addCompletionHandler(product);
                [[SKPaymentQueue defaultQueue] restoreCompletedTransactions];
            });
        };
        
        
        void (^requestCompletionBlock)() = ^{
            SKProduct* product = availableProductsByProductID[featureID];
            NSString* buyButtonTitle = NSLocalizedString(@"Buy", @"Purchase Alert");
            NSString* restorePurchaseButtonTitle = NSLocalizedString(@"Restore Purchases", @"Purchase Alert");
            NSString* cancelButtonTitle = NSLocalizedString(@"Maybe Later", @"Purchase Alert");
            
            if (product) {
                // TODO: add help anchors to the alert messages. This also mean writing help files and mapping help anchors to product IDs.
                if ([SKPaymentQueue canMakePayments]) {
                    if (interactionOption == BSPurchaseInteractionOptionPurchaseWithoutPrompt) {
                        purchaseProduct(product);
                    } else {
                        NSString* messageText = [NSString stringWithFormat:NSLocalizedString(@"Activate %@ for %@?",@"Purchase Alert"),product.localizedTitle,product.localizedPrice];
#if !TARGET_OS_IPHONE
                        dispatch_async(dispatch_get_main_queue(), ^{
                                NSAlert* alert = [NSAlert alertWithMessageText:messageText defaultButton:buyButtonTitle alternateButton:restorePurchaseButtonTitle otherButton:cancelButtonTitle informativeTextWithFormat:@"%@",product.localizedDescription];
                                switch ([alert runModal]) {
                                    case NSAlertDefaultReturn:
                                        purchaseProduct(product);
                                        break;
                                    case NSAlertAlternateReturn:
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
                            UIAlertView* alert = [[UIAlertView alloc] initWithTitle:messageText message:[NSString stringWithFormat:@"%@",product.localizedDescription] delegate:nil cancelButtonTitle:cancelButtonTitle otherButtonTitles:buyButtonTitle, restorePurchaseButtonTitle, nil];
                            BSAlertViewDelegateBlock* alertDelegate = [[BSAlertViewDelegateBlock alloc] initWithAlertView:alert];
                            alertDelegate.didDismissWithButtonIndexBlock = ^(UIAlertView* alertView,NSInteger buttonIndex) {
                                switch (buttonIndex) {
                                    case 1: // buy
                                        purchaseProduct(product);
                                        break;
                                    case 2:
                                        restorePurchase(product);
                                        break;
                                    default:
                                        if (completionHandler) {
                                            completionHandler(NO);
                                        }
                                        break;
                                }
                            };
                            [alert show];
                        });
#endif
                    }
                } else {
                    NSString* messageText = NSLocalizedString(@"Activate Feature",@"Purchase Alert");
#if !TARGET_OS_IPHONE
                    dispatch_async(dispatch_get_main_queue(), ^{
                        NSAlert* alert = [NSAlert alertWithMessageText:messageText defaultButton:restorePurchaseButtonTitle alternateButton:cancelButtonTitle otherButton:nil informativeTextWithFormat:NSLocalizedString(@"Feature %@ requires activation but currently you are not able make purchases from this computer. Would you like to try restoring previous purchases?", @"Purchase alert"),product.localizedTitle];
                        switch ([alert runModal]) {
                            case NSAlertDefaultReturn:
                                restorePurchase(product);
                                break;
                            default:
                                if (completionHandler) {
                                        completionHandler(NO);
                                    };
                                }
                                break;
                        }
                    });
#else
                    dispatch_async(dispatch_get_main_queue(), ^{
                        NSString* informativeText = [NSString stringWithFormat:NSLocalizedString(@"Feature %@ requires activation but currently you are not able make purchases from this device. Would you like to try restoring previous purchases?", @"Purchase alert"),product.localizedTitle];
                        UIAlertView* alert = [[UIAlertView alloc] initWithTitle:messageText message:informativeText delegate:nil cancelButtonTitle:cancelButtonTitle otherButtonTitles:restorePurchaseButtonTitle, nil];
                        BSAlertViewDelegateBlock* alertDelegate = [[BSAlertViewDelegateBlock alloc] initWithAlertView:alert];
                        alertDelegate.didDismissWithButtonIndexBlock = ^(UIAlertView* alertView,NSInteger buttonIndex) {
                            switch (buttonIndex) {
                                case 1: // restore purchase
                                    restorePurchase(product);
                                    break;
                                default:
                                    if (completionHandler) {
                                        completionHandler(NO);
                                    }
                                    break;
                            }
                        };
                        [alert show];
                    });
#endif
                }
            } else {
                NSString* messageText = NSLocalizedString(@"Optional feature requires purchase",@"Purchase Alert");
#if !TARGET_OS_IPHONE
                dispatch_async(dispatch_get_main_queue(), ^{
                    NSAlert* alert = [NSAlert alertWithMessageText:messageText defaultButton:cancelButtonTitle alternateButton:nil otherButton:nil informativeTextWithFormat:NSLocalizedString(@"This feature requires an in-app purchase but the Mac App Store could not be contacted at this time.", @"Purchase Alert")];
                    [alert runModal];
                    completionHandler(NO);
                });
#else
                dispatch_async(dispatch_get_main_queue(), ^{

                    // TODO: test iOS case
                    NSString* informativeText = NSLocalizedString(@"This feature requires an in-app purchase but the App Store could not be contacted at this time.", @"Purchase Alert");
                    UIAlertView* alert = [[UIAlertView alloc] initWithTitle:messageText message:informativeText delegate:nil cancelButtonTitle:cancelButtonTitle otherButtonTitles:nil, nil];
                    BSAlertViewDelegateBlock* alertDelegate = [[BSAlertViewDelegateBlock alloc] initWithAlertView:alert];
                    alertDelegate.didDismissWithButtonIndexBlock = ^(UIAlertView* alertView,NSInteger buttonIndex) {
                        completionHandler(NO);
                    };
                    [alert show];
                });
#endif
            }
        };
        
        SKProduct* product = availableProductsByProductID[featureID];
        if (!product) {
            SKProductsRequest* request = [[SKProductsRequest alloc] initWithProductIdentifiers:[NSSet setWithObject:featureID]];
            request.delegate = self;
            switch (interactionOption) {
                case BSPurchaseInteractionOptionNone:
                    if (completionHandler) {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            completionHandler(NO);
                        });
                    }
                    break;
                case BSPurchaseInteractionOptionPromptToPurchase:
                    objc_setAssociatedObject(request, BSRequestCompletionBlockKey, requestCompletionBlock, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                    break;
                case BSPurchaseInteractionOptionPurchaseWithoutPrompt:
                    objc_setAssociatedObject(request, BSRequestCompletionBlockKey, requestCompletionBlock, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                    break;
                default:
                    break;
            }
            [self.pendingProductsRequests addObject:request];
            [request start];
        } else {
            if (interactionOption != BSPurchaseInteractionOptionNone) {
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

#pragma mark Property Access


@synthesize availableProductsByProductID = _availableProductsByProductID;

-(NSMutableDictionary *)availableProductsByProductID
{
    if (!_availableProductsByProductID) {
        _availableProductsByProductID = [NSMutableDictionary new];
    }
    return _availableProductsByProductID;
}


@synthesize pendingProductsRequests = _pendingProductsRequests;

-(NSMutableSet *)pendingProductsRequests
{
    if (!_pendingProductsRequests) {
        _pendingProductsRequests = [NSMutableSet new];
    }
    return _pendingProductsRequests;
}
#pragma mark SKPaymentTransactionObserver

- (void)paymentQueue:(SKPaymentQueue *)queue updatedTransactions:(NSArray *)transactions
{
    // this may be called in a background thread.
    BSDebugLog(@"Updated transactions: %@",transactions);
    NSMutableDictionary* completionStatus = [NSMutableDictionary dictionaryWithCapacity:transactions.count];
    for (SKPaymentTransaction* transaction in transactions) {
        
        NSString* productID = nil;
        switch (transaction.transactionState) {
            case SKPaymentTransactionStateRestored:
                productID = transaction.originalTransaction.payment.productIdentifier;
                if (productID) {
                    BSDebugLog(@"Restored: %@",productID);
                    completionStatus[productID] = @YES;
                    [queue finishTransaction:transaction];
                }
                break;
            case SKPaymentTransactionStatePurchased:
                productID = transaction.payment.productIdentifier;
                if (productID) {
                    BSDebugLog(@"Purchased: %@",productID);
                    completionStatus[productID] = @YES;
                    [queue finishTransaction:transaction];
                }
                break;
            case SKPaymentTransactionStateFailed: {
                productID = transaction.payment.productIdentifier;
                if (productID) {
                    BSDebugLog(@"Failed: %@",productID);
                    NSError* error = transaction.error;
                    completionStatus[productID] = error ? error : @NO;
                    [queue finishTransaction:transaction];
                }
            }
                break;
        }
    }
    
    if (completionStatus.count > 0) {
        const dispatch_queue_t backgroundQueue = self.backgroundQueue;
        dispatch_async(backgroundQueue, ^{
            NSMutableSet* enabledFeatures = self.enabledFeatures;
            void (^runCompletionBlock)(NSString*,BOOL) = ^(NSString* productID,BOOL valid) {
                NSMutableArray* completionBlocks = _completionBlocksByProductID[productID];
                if (completionBlocks) {
                    BSDebugLog(@"Running %d completion blocks for product ID %@",(int)completionBlocks.count,productID);
                    for (void (^completionBlock)(BOOL) in completionBlocks) {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            completionBlock(valid);
                        });
                    }
                    [_completionBlocksByProductID removeObjectForKey:productID];
                }
                NSDictionary* userInfo = @{
                                           BSFeatureIDKey: productID,
                                           BSFeatureValidKey: @(valid)
                                           };
                dispatch_async(dispatch_get_main_queue(), ^{
                    [[NSNotificationCenter defaultCenter] postNotificationName:BSFeatureValidationNotification object:self userInfo:userInfo];
                });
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
                    SKProduct* product = self.availableProductsByProductID[productID];
#if !TARGET_OS_IPHONE
                    dispatch_async(dispatch_get_main_queue(), ^{

                        NSAlert* alert = nil;
                        if (product) {
                            alert = [NSAlert alertWithMessageText:alertMessage defaultButton:cancelButtonTitle alternateButton:nil otherButton:nil informativeTextWithFormat:NSLocalizedString(@"Failed to enable %@.\nError is: %@", @"Purchase Alert"),product.localizedTitle,error.localizedDescription];
                        } else {
                            alert = [NSAlert alertWithMessageText:alertMessage defaultButton:cancelButtonTitle alternateButton:nil otherButton:nil informativeTextWithFormat:NSLocalizedString(@"Failed to enable product with error: %@", @"Purchase Alert"),error.localizedDescription];
                        }
                        [alert runModal];
                        dispatch_async(backgroundQueue, ^{
                            runCompletionBlock(productID,NO);
                        });
                    });
#else
                    dispatch_async(dispatch_get_main_queue(), ^{
                        NSString* informativeText = product ?
                        [NSString stringWithFormat:NSLocalizedString(@"Failed to enable %@.\nError is: %@", @"Purchase Alert"),product.localizedTitle,error.localizedDescription] :
                        [NSString stringWithFormat:NSLocalizedString(@"Failed to enable product with error: %@", @"Purchase Alert"),error.localizedDescription];
                        UIAlertView* alert = [[UIAlertView alloc] initWithTitle:alertMessage message:informativeText delegate:nil cancelButtonTitle:cancelButtonTitle otherButtonTitles: nil];
                        BSAlertViewDelegateBlock* alertDelegate = [[BSAlertViewDelegateBlock alloc] initWithAlertView:alert];
                        alertDelegate.didDismissWithButtonIndexBlock = ^(UIAlertView* alertView,NSInteger buttonIndex) {
                            dispatch_async(backgroundQueue, ^{
                                runCompletionBlock(productID,NO);
                            });
                        };
                        [alert show];
                    });
#endif
                }
            }];
            // run everything else (if any leftovers) as "feature not valid"
            if (_completionBlocksByProductID.count > 0) {
                NSDictionary* completionBlockCopy = [_completionBlocksByProductID copy];
                [completionBlockCopy enumerateKeysAndObjectsUsingBlock:^(NSString* productID, void(^completionBlock)(BOOL), BOOL *stop) {
                    runCompletionBlock(productID,NO);
                }];
            }
            _completionBlocksByProductID = nil;
        });
    }
}


- (void)paymentQueue:(SKPaymentQueue *)paymentQueue restoreCompletedTransactionsFailedWithError:(NSError *)error
{
    BSDebugLog(@"Restore failed: %@",error);
    NSString* messageText = NSLocalizedString(@"Failed to restore purchases", @"Purchase Alert");
    NSString* cancelButtonText = NSLocalizedString(@"Don't Restore Purchases",@"Purchase Alert");
    NSString* retryButtonText = NSLocalizedString(@"Try Again", @"Purchase Alert");

#if !TARGET_OS_IPHONE
    dispatch_async(dispatch_get_main_queue(), ^{
        NSAlert* alert = [NSAlert alertWithMessageText:messageText defaultButton:cancelButtonText alternateButton:retryButtonText otherButton:nil informativeTextWithFormat:NSLocalizedString(@"Mac App Store failed to restored transactions with error: %@", @"Purchase Alert"),error.localizedDescription];
        switch ([alert runModal]) {
            case NSAlertAlternateReturn:
                [paymentQueue restoreCompletedTransactions];
                break;
        }
    });
#else
    dispatch_async(dispatch_get_main_queue(), ^{
        NSString* informativeText = [NSString stringWithFormat:NSLocalizedString(@"App Store failed to restored transactions with error: %@", @"Purchase Alert"),error.localizedDescription];
        UIAlertView* alert = [[UIAlertView alloc] initWithTitle:messageText message:informativeText delegate:nil cancelButtonTitle:cancelButtonText otherButtonTitles:retryButtonText, nil];
        BSAlertViewDelegateBlock* alertDelegate = [[BSAlertViewDelegateBlock alloc] initWithAlertView:alert];
        alertDelegate.didDismissWithButtonIndexBlock = ^(UIAlertView* alertView,NSInteger buttonIndex) {
            switch (buttonIndex) {
                case 1: // retry
                    [paymentQueue restoreCompletedTransactions];
                    break;
            }
        };
        [alert show];
    });

#endif
}

#pragma mark SKProductsRequestDelegate


-(void)productsRequest:(SKProductsRequest *)request didReceiveResponse:(SKProductsResponse *)response
{
    BSDebugLog(@" products count: %d invalid products count: %d",(int)response.products.count,(int)response.invalidProductIdentifiers.count);

    NSArray* products = [response.products copy];
    dispatch_async(self.backgroundQueue, ^{
        NSMutableDictionary* availableProductsByProductID = self.availableProductsByProductID;
        for (SKProduct* product in products) {
            BSDebugLog(@"product response: %@",product.productIdentifier);
            availableProductsByProductID[product.productIdentifier] = product;
        }
    });
}

- (void)requestDidFinish:(SKRequest *)request
{
    void(^completionBlock)() = objc_getAssociatedObject(request, BSRequestCompletionBlockKey);
    objc_setAssociatedObject(request, BSRequestCompletionBlockKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    dispatch_async(self.backgroundQueue, ^{
        [self.pendingProductsRequests removeObject:request];
        if (completionBlock) {
            completionBlock();
        }
    });
}

- (void)request:(SKRequest *)request didFailWithError:(NSError *)error
{
    BSDebugLog(@"Request %@ failed: %@",request,error);
    void(^completionBlock)() = objc_getAssociatedObject(request, BSRequestCompletionBlockKey);
    objc_setAssociatedObject(request, BSRequestCompletionBlockKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    dispatch_async(self.backgroundQueue, ^{
        if (completionBlock) {
            completionBlock();
        }
        [self.pendingProductsRequests removeObject:request];
    });
}

@end



#if !TARGET_OS_IPHONE
NSString* BSFeatureManagerStashedAppStoreLicenseFileName()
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