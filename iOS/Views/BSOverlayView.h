//
//  BSOverlayView.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-01-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface BSOverlayView : UIView

@property (nonatomic,weak) UIView* backgroundView;

-(void) recacheBackgroundView;

@end
