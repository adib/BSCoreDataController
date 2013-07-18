//
//  BSSpeechTypeSelectionViewControllerIOS.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 18-07-13.
//
//

#import <UIKit/UIKit.h>

@class BSSpeechType;

@interface BSSpeechTypeSelectionViewControllerIOS : UIViewController

@property (nonatomic,strong) NSManagedObjectContext* managedObjectContext;

@property (nonatomic,strong) BSSpeechType* selectedSpeechType;


@end
