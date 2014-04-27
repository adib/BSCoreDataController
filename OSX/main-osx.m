//
//  main.m
//  SpeechTimer
//
//  Created by Sasmito Adibowo on 20-06-13.
//
//

#import <Cocoa/Cocoa.h>

#if !defined(BETA_VERSION)
#import "receigen_receipt_osx.h"
#endif

int main(int argc, char *argv[])
{
#if !defined(BETA_VERSION)
    return CheckReceiptAndRun(argc,(const char**) argv);
#else
    return NSApplicationMain(argc, (const char **)argv);
#endif
}
