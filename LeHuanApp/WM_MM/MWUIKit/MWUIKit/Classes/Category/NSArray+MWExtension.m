//
//  NSArray+MWExtension.m
//  MWUIKit
//
//  Created by xqh on 2022/1/18.
//

#import "NSArray+MWExtension.h"

@implementation NSArray (MWExtension)

- (NSArray *)mwui_mapWithBlock:(id (NS_NOESCAPE^)(id item))block {
    if (!block) {
        return self;
    }

    NSMutableArray *result = [[NSMutableArray alloc] initWithCapacity:self.count];
    for (NSInteger i = 0; i < self.count; i++) {
        [result addObject:block(self[i])];
    }
    return [result copy];
}

@end
