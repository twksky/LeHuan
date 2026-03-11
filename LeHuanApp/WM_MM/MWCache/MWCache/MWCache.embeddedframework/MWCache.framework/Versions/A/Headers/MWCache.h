//
//  MWCache.h
//  MWCache
//
//  Created by alfie on 2020/8/23.
//
//  Version：2.2.1
//  1、修复Group设置时的bug


#import <Foundation/Foundation.h>
#import "MWCacheDefines.h"

/// 返回用户Id，以使用用户私有数据功能
@protocol MWCacheDelegate <NSObject>

/// 返回用户Id
+ (NSString *)userId;

@end


/// 如果开发者希望自定义序列化，需要模型类实现以下方法
@protocol MWCacheCustomTransformModelDelegate <NSObject>

/*!
 * @brief 自定义反序列化
 *
 * @param data 磁盘中的存储数据
 * @return 返回反序列化后的模型
 */
+ (id)customTransformModelFromData:(id)data;

/*!
 * @brief 自定义序列化
 *
 * @param model 模型数据
 * @return 返回模型序列化后的数据
 */
+ (id)customTransformDataFromModel:(id)model;

@end


@interface MWCache : NSObject

/*!
 * @brief 设置MWCache的代理
 */
@property (class) Class <MWCacheDelegate> delegate;


/*!
 * @brief 存储数据
 *
 * @param object 存储的对象
 * @param key    存储的key，使用URL的书写格式：Scheme + 自定义key + 参数， 使用URL的端口路径作为存储的key
 *               设置多个参数时，不同参数使用 & 符号连接 例如：@"d://Album?copy=1&user=1&class=MOAlbumModel"
 *
 * @note Scheme使用说明：
 * @note 内存存储(m://)：      示例：@"m://Album"  Scheme使用 m://，Album为自定义的key
 * @note 沙盒存储(u://)：      示例：@"u://Album"  Scheme使用 u://，Album为自定义的key
 * @note keychain存储(k://)： 示例：@"k://Album"  Scheme使用 k://，Album为自定义的key
 * @note 数据库存储(db://)：      示例：@"db://Album"  Scheme使用 db://，Album为自定义的key
 * @note 存储方式可任意组合，例如内存+磁盘(mu://)：示例：@"mu://Album"   Scheme使用 mu://，Album为自定义的key

 * @note 参数使用说明：
 * @note class   自定义数据需要设置类型参数，示例：@"u://Album?class=MOAlbumModel"
 * @note default 默认返回值，当存储的数据为nil时，会返回该默认值，示例： @"u://boolValue?default=1"
 * @note user    是否用户私有数据，默认0，示例： @"u://Album?user=1"
 * @note clear   数据清空类型，默认2，详细说明参考枚举 MWCacheClearType，示例：@"m://Album?clear=0"
 * @note atomic  是否原子性，默认0，如果要保证数据的线程安全，需要设置atomic=1，示例：@"m://Album?atomic=1"
 * @note copy    是否深拷贝，内存存储默认0，磁盘存储只能是深拷贝
 *               设置isCopy=1可以让内存存储的数据，每次读取都先进行深拷贝，示例： @"m://Album?isCopy=1"
 */
+ (void)setObject:(id)object forKey:(NSString *)key;


/*!
 * @brief 读取数据
 * @param key 规则同上
 */
+ (id)objectForKey:(NSString *)key;


/*!
 * @brief 同步清空缓存
 *
 * @param option 清空类型
 *
 * @note MWCacheClearOptionCustom    只清空设置clear=3的自定义内存和磁盘数据
 * @note MWCacheClearOptionAllMemory 清空除了Never类型的内存数据
 * @note MWCacheClearOptionAllDisk   清空除了Never类型的磁盘数据
 * @note MWCacheClearOptionAllCache  清空除了Never类型的内存和磁盘数据
 */
+ (void)clearCache:(MWCacheClearOption)option;


/*!
 * @brief 异步清空缓存，子线程
 *
 * @param option 清空类型
 * @param completion 清空完成回调
 *
 * @note  清空完成后，会默认回到主线程
 */
+ (void)clearCache:(MWCacheClearOption)option completion:(void (^)(void))completion;


/**
 * @brief 存储数据，该方法不对外开放
 */
+ (void)setObject:(void *)object forKey:(NSString *)key encodeType:(char *)encodeType;


/**
 * @brief 读取数据，该方法不对外开放
 */
+ (void *)objectForKey:(NSString *)key encodeType:(char *)type;


@end

