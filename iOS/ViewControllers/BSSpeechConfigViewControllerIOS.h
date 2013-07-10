//
//  BSSpeechConfigViewControllerIOS.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-07-13.
//
//

#import <UIKit/UIKit.h>

@interface BSSpeechConfigViewControllerIOS : UITableViewController

@property (nonatomic,strong) NSMutableArray* speechTypes;
@property (nonatomic,strong) NSManagedObjectContext* managedObjectContext;


@end
