//
//  BSSpeechConfigViewControllerIOS_Protected.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 18/8/19.
//  Copyright © 2019 Basil Salad Software. All rights reserved.
//

#ifndef BSSpeechConfigViewControllerIOS_Protected_h
#define BSSpeechConfigViewControllerIOS_Protected_h

#import "BSSpeechConfigViewControllerIOS.h"

@interface BSSpeechConfigViewControllerIOS ()

@property (nonatomic,strong) NSIndexPath* editingIndexPath;
@property (nonatomic,strong) UIBarButtonItem* addButton;
-(void) configureNavigationButtons;

@end


#endif /* BSSpeechConfigViewControllerIOS_Protected_h */
