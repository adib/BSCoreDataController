//
//  BSAdvertisingManager.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 01-01-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//
#import <iAd/iAd.h>
#import "BSAdvertisingManager.h"

@interface BSAdvertisingManager ()<ADBannerViewDelegate>

@property (nonatomic,strong,readonly) ADBannerView* iAdView;
@property (nonatomic,strong,readonly) UIView* currentBannerView;
@end

@implementation BSAdvertisingManager {
    UIInterfaceOrientation _interfaceOrientation;
    BOOL _isAdvertising;
    BOOL _iAdReady;
}

-(void) startAdvertising
{
    if (_isAdvertising) {
        return;
    }
    _isAdvertising = YES;
    
    [self iAdView];
    
    
    UIView* curView = self.currentBannerView;
    if (curView && !curView.superview) {
        BOOL showNow = _iAdReady;
        if (showNow) {
            [self.delegate advertisingManager:self displayBannerAdView:curView animated:YES];
        }
    }
}

-(void) stopAdvertising
{
    if (!_isAdvertising) {
        return;
    }
    _isAdvertising = NO;
    
    UIView* curView = self.currentBannerView;
    if (curView.superview) {
        [self.delegate advertisingManager:self removeBannerAdView:curView animated:YES];
    }
}

- (void)willRotateToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation duration:(NSTimeInterval)duration {
    // remove ad
    if (_isAdvertising) {
        UIView* curView = self.currentBannerView;
        [self.delegate advertisingManager:self removeBannerAdView:curView animated:YES];
        
        // remove iAds
        _iAdReady = NO;
    }
    _interfaceOrientation = toInterfaceOrientation;
}


-(BOOL) showAdvertisement:(BOOL) show animated:(BOOL) animated
{
    if(show && (!_isAdvertising || !_iAdReady)) {
        return NO;
    }
    
    UIView* adView = self.currentBannerView;
    // TODO: probably should remove from old delegate?
    if(show) {
        return [self.delegate advertisingManager:self displayBannerAdView:adView animated:animated];
    } else {
        return [self.delegate advertisingManager:self removeBannerAdView:adView animated:animated];
    }
}


#pragma mark Property Access

-(UIView*) currentBannerView
{
    // no other advertising views as of now.
    return [self iAdView];
}

@synthesize iAdView = _iAdView;

-(ADBannerView *)iAdView
{
    if(!_iAdView) {
        _iAdView = [[ADBannerView alloc] initWithAdType:ADAdTypeBanner];
        _iAdView.delegate = self;
    }
    return _iAdView;
}

@synthesize delegate = _delegate;

-(void)setDelegate:(id<BSAdvertisingManagerDelegate>)delegate
{
    if(_delegate != delegate) {
        if(_delegate && _iAdView.superview) {
            [_delegate advertisingManager:self removeBannerAdView:_iAdView animated:NO];
        }
        _delegate = delegate;
        if(_isAdvertising && self.iAdView.bannerLoaded) {
            [_delegate advertisingManager:self displayBannerAdView:self.iAdView animated:YES];
        }
    }
}


#pragma mark ADBannerViewDelegate

- (void)bannerViewDidLoadAd:(ADBannerView *)banner
{
    _iAdReady = YES;
    if (_isAdvertising) {
        UIView* curView = self.currentBannerView;
        if (curView == banner && !banner.superview) {
            
            /*
            CGRect bannerFrame = banner.frame;
            
            if (CGRectIsEmpty(bannerFrame)) {
                // empty? reset it.
                bannerFrame.size = [ADBannerView sizeFromBannerContentSizeIdentifier:banner.currentContentSizeIdentifier];
                banner.frame = bannerFrame;
            }*/
            // display the ad now
            [self.delegate advertisingManager:self displayBannerAdView:curView animated:YES];
        }
    }
}


- (void)bannerView:(ADBannerView *)banner didFailToReceiveAdWithError:(NSError *)error
{
    BSDebugLog(@"failed to receive ad: %@",error);
    _iAdReady = NO;
    
    // switch to another advertisement provider if there's any
}
@end
