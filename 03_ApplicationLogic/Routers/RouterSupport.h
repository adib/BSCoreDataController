//
//  RouterSupport.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 26/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
#endif

NS_ASSUME_NONNULL_BEGIN


@protocol BSPresentationController<NSObject>

- (void) presentController:(id<BSPresentationController>)viewControllerToPresent animated: (BOOL)flag completion:(void (^ _Nullable)(void))completion;

- (void)dismissControllerAnimated: (BOOL)flag completion: (void (^ __nullable)(void))completion;

#if TARGET_OS_IPHONE

@property(nonatomic,readonly) UITraitCollection *traitCollection;

#endif

@end

#if TARGET_OS_IPHONE

@interface UIViewController(BSPresentationController) <BSPresentationController>

@end

#endif


NS_ASSUME_NONNULL_END
