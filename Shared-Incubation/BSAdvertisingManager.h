//
//  BSAdvertisingManager.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 01-01-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "FoundationAdditions.h"

// --
@class BSAdvertisingManager;
// --

@protocol BSAdvertisingManagerDelegate <NSObject>


#if TARGET_OS_IPHONE
-(BOOL) advertisingManager:(BSAdvertisingManager*) mgr displayBannerAdView:(UIView*) bannerView animated:(BOOL) animated;

-(BOOL) advertisingManager:(BSAdvertisingManager*) mgr removeBannerAdView:(UIView*) bannerView animated:(BOOL) animated;
#endif // TARGET_OS_IPHONE

@optional;
-(BOOL) advertisingManagerShouldDisplayAd:(BSAdvertisingManager*) mgr;

@end

// ---

@interface BSAdvertisingManager : NSObject

// assign this to the current view controller.
@property (nonatomic,weak) id<BSAdvertisingManagerDelegate> delegate;

@property (nonatomic) BOOL enableBannerAd;

-(void) startAdvertising;

-(void) stopAdvertising;

-(BOOL) showAdvertisement:(BOOL) show animated:(BOOL) animated;

-(void)setDelegate:(id<BSAdvertisingManagerDelegate>)delegate animated:(BOOL) animated;

@end

DECLARE_SIMPLE_SINGLETON_FOR_CLASS(BSAdvertisingManager)
