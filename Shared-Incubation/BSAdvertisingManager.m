//
//  BSAdvertisingManager.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 01-01-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//
#import <iAd/iAd.h>
#import "BSAdvertisingManager.h"

@interface BSAdvertisingManager ()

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
    // no advertising views as of now.
    return nil;
}


@synthesize delegate = _delegate;

-(void)setDelegate:(id<BSAdvertisingManagerDelegate>)delegate
{
    [self setDelegate:delegate animated:NO];
}


-(void)setDelegate:(id<BSAdvertisingManagerDelegate>)delegate animated:(BOOL)animated
{
    if(_delegate != delegate) {
        UIView* adView = self.currentBannerView;
        if(_delegate) {
            [_delegate advertisingManager:self removeBannerAdView:adView animated:animated];
        }
        _delegate = delegate;
        if(_isAdvertising) {
            BOOL showAd = YES;
            if ([delegate respondsToSelector:@selector(advertisingManagerShouldDisplayAd:)]) {
                showAd = [delegate advertisingManagerShouldDisplayAd:self];
            }
            if (showAd) {
                [delegate advertisingManager:self displayBannerAdView:adView animated:animated];
            }
        }
    }
}

@end

SYNTHESIZE_SIMPLE_SINGLETON_FOR_CLASS(BSAdvertisingManager)

