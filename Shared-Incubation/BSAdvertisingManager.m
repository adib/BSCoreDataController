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
        [self showAdvertisement:showNow animated:YES];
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
        [self showAdvertisement:NO animated:YES];
    }
}

- (void)willRotateToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation duration:(NSTimeInterval)duration {
    // remove ad
    if (_isAdvertising) {
        UIView* curView = self.currentBannerView;
        [self.delegate advertisingManager:self removeBannerAdView:curView animated:YES];
        _iAdReady = NO;
    }
    _interfaceOrientation = toInterfaceOrientation;
}


-(BOOL) showAdvertisement:(BOOL) show animated:(BOOL) animated
{
    id<BSAdvertisingManagerDelegate> delegate = self.delegate;
    if((show && (!_isAdvertising || !_iAdReady)) || !delegate) {
        return NO;
    }
    
    UIView* adView = self.currentBannerView;
    if(show) {
        BOOL displayAd = YES;
        if ([delegate respondsToSelector:@selector(advertisingManagerShouldDisplayAd:)]) {
            displayAd = [delegate advertisingManagerShouldDisplayAd:self];
        }
        
        if (displayAd) {
            return [delegate advertisingManager:self displayBannerAdView:adView animated:animated];
        }
        return NO;
    } else {
        return [delegate advertisingManager:self removeBannerAdView:adView animated:animated];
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
        if (!_isAdvertising) {
            return nil;
        }
        _iAdView = [[ADBannerView alloc] initWithAdType:ADAdTypeBanner];
        _iAdView.delegate = self;
    }
    return _iAdView;
}

@synthesize delegate = _delegate;

-(void)setDelegate:(id<BSAdvertisingManagerDelegate>)delegate
{
    [self setDelegate:delegate animated:NO];
}


-(void)setDelegate:(id<BSAdvertisingManagerDelegate>)delegate animated:(BOOL)animated
{
    if(_delegate != delegate) {
        if(_delegate && _iAdView.superview) {
            [_delegate advertisingManager:self removeBannerAdView:_iAdView animated:animated];
        }
        _delegate = delegate;
        if(_isAdvertising && self.iAdView.bannerLoaded) {
            BOOL showAd = YES;
            if ([delegate respondsToSelector:@selector(advertisingManagerShouldDisplayAd:)]) {
                showAd = [delegate advertisingManagerShouldDisplayAd:self];
            }
            if (showAd) {
                [delegate advertisingManager:self displayBannerAdView:self.iAdView animated:animated];
            }
        }
    }
}
#pragma mark ADBannerViewDelegate

- (void)bannerViewDidLoadAd:(ADBannerView *)banner
{
    DDLogDebug(@"ad loaded: %@",banner);
    _iAdReady = YES;
    if (_isAdvertising) {
        UIView* curView = self.currentBannerView;
        if (curView == banner && !banner.superview) {
            [self showAdvertisement:YES animated:YES];
        }
    }
}


- (void)bannerView:(ADBannerView *)banner didFailToReceiveAdWithError:(NSError *)error
{
    DDLogDebug(@"failed to receive ad: %@",error);
    _iAdReady = NO;
    
    // switch to another advertisement provider if there's any
}
@end

SYNTHESIZE_SIMPLE_SINGLETON_FOR_CLASS(BSAdvertisingManager)

