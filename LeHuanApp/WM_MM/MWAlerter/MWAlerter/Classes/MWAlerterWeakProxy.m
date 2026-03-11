//
//  MWAlerterWeakProxy.m
//  MWAlerter
//
//  Created by apple on 2022/5/18.
//

#import "MWAlerterWeakProxy.h"

@implementation MWAlerterWeakProxy

- (void)dealloc {
    [NSNotificationCenter.defaultCenter postNotificationName:@"MWAlerterNotificationProxyDealloc" object:self];
}

@end
