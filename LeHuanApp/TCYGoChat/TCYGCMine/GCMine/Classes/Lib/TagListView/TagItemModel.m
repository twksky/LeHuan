//
//  TagItemModel.m
//
//  Created by Yufei on 2022/1/13.
//  Copyright © 2022 zhangguobing. All rights reserved.
//

#import "TagItemModel.h"

@implementation TagItemModel

- (instancetype)initWithStr:(NSString *)str {
    if (self = [super init]) {
        self.str = str;
    }
    return self;
}

@end
