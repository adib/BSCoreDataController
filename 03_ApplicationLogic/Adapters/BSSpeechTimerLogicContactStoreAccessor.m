//
//  BSSpeechTimerLogicContactStoreAccessor.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 17/6/23.
//  Copyright © 2023 Basil Salad Software. All rights reserved.
//

#import <Contacts/Contacts.h>

#import "BSSpeechTimerLogicContactStoreAccessor.h"

@interface BSSpeechTimerLogicContactStoreAccessor ()

@property (nonatomic,strong,readonly) CNContactStore* contactStore;

@end

@implementation BSSpeechTimerLogicContactStoreAccessor

-(instancetype) init
{
    if(self = [super init]) {
    #if TARGET_OS_IPHONE
        NSNotificationCenter* defaultCenter = [NSNotificationCenter defaultCenter];
        [defaultCenter addObserver:self selector:@selector(didReceiveMemoryWarning:) name:UIApplicationDidReceiveMemoryWarningNotification object:nil];
    #endif // TARGET_OS_IPHONE
        
    }
    return self;
}


-(void) dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];

    [self cleanupAddressBook];
}

-(void) cleanupAddressBook
{
    _contactStore = nil;
}


-(void) didReceiveMemoryWarning:(NSNotification*) notification
{
    [self cleanupAddressBook];
}


#pragma mark - Property Access


@synthesize contactStore = _contactStore;

-(CNContactStore *)contactStore {
    if (!_contactStore) {
        _contactStore = [CNContactStore new];
    }
    return _contactStore;
}

#pragma mark - BSSpeechTimerLogicContactAccessor

- (NSSet<NSString *> * _Nullable)lookupEmailFromUnifiedContactIdentifier:(NSString * _Nullable)contactIdentifier
{
    if(!contactIdentifier) {
        return nil;
    }
    NSArray* keysToFetch = @[CNContactEmailAddressesKey];
    CNContactStore* contactStore = self.contactStore;
    NSError* contactFetchError = nil;
    CNContact* contact = [contactStore unifiedContactWithIdentifier:contactIdentifier keysToFetch:keysToFetch error:&contactFetchError];
    if (contact) {
        NSArray <CNLabeledValue<NSString *> *> *emailAddressValues = contact.emailAddresses;
        if (emailAddressValues) {
            NSMutableSet* emailAddresses = [NSMutableSet setWithCapacity:[emailAddressValues count]];
            for (CNLabeledValue* value in emailAddressValues) {
                NSString* str = [value value];
                if ([str isKindOfClass:[NSString class]]) {
                    [emailAddresses addObject:str];
                }
            }
            DDLogDebug(@"emailAddresses: %@",emailAddresses);
            return emailAddresses;
        }
    } else if (contactFetchError) {
        DDLogWarn(@"Error fetching contact: %@",contactFetchError);
    }
    return nil;

}

@end
