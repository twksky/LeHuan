//
//  MWCache+Disk.m
//  MWCache_Example
//
//  Created by alfie on 2020/11/29.
//  Copyright © 2020 yxh418983798. All rights reserved.
//

#import "MWCache+Disk.h"


#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-property-implementation"
#pragma clang diagnostic ignored "-Wint-to-void-pointer-cast"
#pragma clang diagnostic ignored "-Wint-conversion"

@implementation MWCache (Disk)

/// 设置默认为YES
MWCACHE_VALUE_IMPLEMENTATION(BOOL, boolCache, @"db://boolCache?default=1")

/// 设置默认为100
MWCACHE_VALUE_IMPLEMENTATION(int, intCache, @"db://intCache?default=100")

/// 设置默认为11.11
MWCACHE_OBJ_IMPLEMENTATION(NSNumber *, floatCache, @"db://floatCache?default=11.11")

/// 设置默认为@"alfie"
MWCACHE_IMPLEMENTATION(NSString *, stringCache, @"db://stringCache?default=alfie")

/// 自定义类型无法设置默认值
MWCACHE_IMPLEMENTATION(MWModel *, data, @"db://MWModel?class=MWModel&user=1")

/// 自定义类型无法设置默认值
MWCACHE_IMPLEMENTATION(NSArray <MWModel *> *, dataArray, @"u://dataArray?class=MWModel")

MWCACHE_IMPLEMENTATION(NSMutableDictionary *, dic, @"k://dics?default=NSMutableDictionary.new")

/// 设置默认颜色为蓝色，如果默认值方式为方法调用，则不需要设置class=UIColor
MWCACHE_IMPLEMENTATION(UIColor *, color1, @"db://color1?default=UIColor.blueColor")
/// 设置默认颜色为自定义的十六进制，需要设置class=UIColor
MWCACHE_IMPLEMENTATION(UIColor *, color2, @"db://color2?default=#00d394&class=UIColor")

@end

#pragma clang diagnostic pop


