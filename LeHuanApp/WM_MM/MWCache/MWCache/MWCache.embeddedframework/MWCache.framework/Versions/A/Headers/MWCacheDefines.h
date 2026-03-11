//
//  MWCacheDefines.h
//  Pods
//
//  Created by alfie on 2021/12/2.
//

#ifndef MWCacheDefines_h
#define MWCacheDefines_h


/// 宏定义：在 .h文件 声明一个需要存储的数据
#define MWCACHE_PROPERTY(type, name) \
@property (class) type name; \
@property type name;

/// 宏定义：在 .m文件 添加对象类型存储的实现
#define MWCACHE_IMPLEMENTATION(type, name, key)  MWCACHE_OBJ_IMPLEMENTATION(type, name, key)
#define MWCACHE_OBJ_IMPLEMENTATION(type, name, key) \
+ (NSString *)af_clear_key_##name { \
    return key;\
} \
+ (void)af_setter_##name:(type)name  { \
    [self setObject:name forKey:key]; \
} \
+ (type)name { \
    return [self objectForKey:key]; \
}

/// 宏定义：在 .m文件 添加值类型存储的实现
#define MWCACHE_VALUE_IMPLEMENTATION(type, name, key) \
+ (NSString *)af_clear_key_##name { \
    return key;\
} \
+ (void)af_setter_##name:(type)name  { \
    [self setObject:(void *)name forKey:key encodeType:@encode(type)]; \
} \
+ (type)name { \
    return [self objectForKey:key encodeType:@encode(type)]; \
}


#pragma mark - url-key的说明
static NSString * const UserDefaultsScheme = @"u"; // 沙盒存储，旧版本中使用@"d"，新版本中修改成了@"u"，并做了兼容处理
static NSString * const MemoryScheme       = @"m"; // 内存缓存
static NSString * const KeychainScheme     = @"k"; // Keychain存储
static NSString * const DatabaseScheme     = @"db"; // 数据库存储
static NSString * const CacheOption_Class     = @"class";   // 转化模型的类
static NSString * const CacheOption_Default   = @"default"; // 设置默认值，当存储的数据为空时会返回该默认值，自定义类型数据：default=MWModel.new
static NSString * const CacheOption_isUser    = @"user";    // 是否用户私有数据，默认NO
static NSString * const CacheOption_ClearType = @"clear";   // 在外部调用清空数据的方法时，是否清空该数据，默认为clear=2
static NSString * const CacheOption_isCopy    = @"copy";    // 是否深拷贝
static NSString * const CacheOption_Group    = @"group";    // APP的Group名称


#pragma mark - 清空缓存类型
typedef NS_ENUM(NSUInteger, MWCacheClearType) {
    MWCacheClearTypeNever           = 0, /// 永不清空
    MWCacheClearTypeOnMemoryWarning = 1, /// 在产生内存警报时自动清空数据，只清空设置clear=1的内存存储的数据
    MWCacheClearTypeDefault         = 2, /// 默认，只有调用清空AllMemory或者AllDisk时才会被清空
    MWCacheClearTypeCustom          = 3, /// 自定义内存清空类型，清空设置clear=2的内存数据，需要外部手动调用clearCache:方法
};


#pragma mark - 清空缓存类型
typedef NS_ENUM(NSUInteger, MWCacheClearOption) {
    MWCacheClearOptionCustom,    /// 自定义内存清空类型，清空设置clear=3的内存数据，需要外部手动调用clearCache:方法
    MWCacheClearOptionAllMemory, /// 除了Never类型的内存数据以外，全部都会清空，需要外部手动调用clearCache:方法
    MWCacheClearOptionAllDisk,   /// 除了Never类型的磁盘数据以外，全部都会清空，需要外部手动调用clearCache:方法
    MWCacheClearOptionAllCache,  /// 除了Never类型的数据以外，全部都会清空，需要外部手动调用clearCache:方法
};


#endif /* MWCacheDefines_h */
