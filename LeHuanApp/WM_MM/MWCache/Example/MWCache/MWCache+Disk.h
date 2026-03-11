//
//  MWCache+Disk.h
//  MWCache_Example
//
//  Created by alfie on 2020/11/29.
//  Copyright © 2020 yxh418983798. All rights reserved.
//

#import <MWCache/MWCache.h>

@class MWModel;
NS_ASSUME_NONNULL_BEGIN

@interface MWCache (Disk)


/// 定义一个布尔类型的变量
MWCACHE_PROPERTY(BOOL, boolCache) 

/// 定义一个int类型的变量
MWCACHE_PROPERTY(int, intCache)

/// 定义一个浮点型的变量，需要用NSNumber
MWCACHE_PROPERTY(NSNumber *, floatCache)

/// 定义一个字符串变量
MWCACHE_PROPERTY(NSString *, stringCache)

/// 定义一个自定义类型数据
MWCACHE_PROPERTY(MWModel *, data)

/// 定义一个数组的自定义类型
MWCACHE_PROPERTY(NSArray <MWModel *> *, dataArray)

/// 定义一个字典类型的数据
MWCACHE_PROPERTY(NSMutableDictionary *, dic)

/// 定义一个颜色类型的数据
MWCACHE_PROPERTY(UIColor *, color1)
MWCACHE_PROPERTY(UIColor *, color2)


@end

NS_ASSUME_NONNULL_END




