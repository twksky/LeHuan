//
//  MWDataSync.h
//  MWDataSync
//
//  Created by alfie on 2022/2/9.
//
//  数据同步框架，V 1.1.0
//  1、优化了属性同步
//  2、新增了通过object来监听/移除同步事件

#import <Foundation/Foundation.h>

/*!
 * @enum  MWDataSyncOption
 * @brief 同步属性的方式
 */
typedef NS_ENUM(NSUInteger, MWDataSyncOption) {
    MWDataSyncOption_All,       ///< 同步所有字段
    MWDataSyncOption_Whitelist, ///< 同步白名单字段
    MWDataSyncOption_Blacklist, ///< 同步黑名单以外的字段
};

/*!
 * @typedef MWDataSyncBlock
 * @brief   同步的Block回调
 * 
 * @param object     发出同步的数据对象
 * @param properties 同步的字段列表
 * @param option     同步的字段更新方式
 */
typedef void (^MWDataSyncBlock)(id object, NSArray <NSString *> *properties, MWDataSyncOption option);


/*!
 * @define MWDS_PROPERTY
 * @brief  注册属性，在.h文件中进行声明
 */
#define MWDS_PROPERTY(property) \
- (instancetype)property; \

/*!
 * @define MWDS_IMPLEMENTATION
 * @brief  实现属性方法，在.m文件中进行声明
 *
 * @param class  属性所属的类
 * @param property 属性
 */
#define MWDS_IMPLEMENTATION(class, property) \
- (void)mwds_update_##class##_##property##_obj1:(class *)obj1 obj2:(class *)obj2 { \
    if (obj1.property != obj2.property) obj1.property = obj2.property; \
} \
- (instancetype)property {\
    return [self addProperty:@#property]; \
}\

/*!
 * @define MWDS_Sync
 * @brief  同步数据，更新白名单字段
 *
 * @param object     更新的数据对象
 * @param properties 更新的字段列表，支持链式调用
 */
#define MWDS_Sync(object, properties) \
[[[MWDataSync alloc] initWithOption:MWDataSyncOption_Whitelist].properties syncObject:object];

/*!
 * @define MWDS_SyncBlacklist
 * @brief  同步数据，更新黑名单以外的字段
 *
 * @param object     更新的数据对象
 * @param properties 更新的字段列表，支持链式调用
 */
#define MWDS_SyncBlacklist(object, properties) \
[[[MWDataSync alloc] initWithOption:MWDataSyncOption_Blacklist].properties syncObject:object];

/*!
 * @define MWDS_SyncAllProperties
 * @brief  同步数据，更新所有字段
 *
 * @param object     更新的数据对象
 * @param properties 更新的字段列表，支持链式调用
 *
 * @discussion
 * 慎用该方法！建议开发者尽量使用白名单方法来更新
 * 如果数据存在本地手动管理的字段，使用该方法也会强制更新，可能会造成无法预知的后果
 * 例如：本地的UserModel存在一个status字段代表状态正常，但请求某个接口服务端未返回status字段
 * 此时如果更新全部字段，会造成本地的status变成空值，进而产生bug
 */
#define MWDS_SyncAllProperties(object) \
[[[MWDataSync alloc] initWithOption:MWDataSyncOption_All] syncObject:object];

/*!
 * @define MWDS_IsEqual
 * @brief  判断两个字段是否相同
 *
 * @param arg 外部的字段变量
 * @param property 要判断的字段，支持代码提示
 */
#define MWDS_IsEqual(arg, property) [arg isEqualToString:@(((void)MWDataSync.new.property, #property))]


@protocol MWDataSyncDelegate <NSObject>

/// 即将同步数据，在这里将数据更新到本地，注意不要使用异步更新
+ (void)willSyncObj:(id)obj properties:(NSArray <NSString *> *)properties option:(MWDataSyncOption)option;

/// 返回数据同步对应的事件名，一个数据可以绑定多个事件，如果不需要跨数据类型进行同步，则直接使用类名作为事件名即可
+ (NSArray <NSString *> *)registerEventsForObject:(id)obj;

/// 返回数据唯一标识的一个Key，一般是id
+ (NSString *)registerUniqueIdForObject:(id)obj;

@end


@interface MWDataSync : NSObject

/*!
 * @brief 设置MWDataSync的代理
 */
@property (class) Class <MWDataSyncDelegate> delegate;

/*!
 * @brief 添加要同步的数据对象，如果uid未变化，则不会重复添加
 *
 * @param object 要同步的数据对象, 添加后，当发生同步事件时，object的属性会自动更新
 */
+ (void)addSyncObject:(id)object;

/*!
 * @brief 移除要同步的数据对象
 * @note  MWDataSync的监听事件是安全的，不调用removeSyncObject也不会造成内存泄露
 *
 * @param object 要移除的数据对象
 */
+ (void)removeSyncObject:(id)object;

/*!
 * @brief 添加监听同步事件
 *
 * @param observer  监听的对象，监听事件的生命周期跟随对象
 * @param event     监听的事件名，与代理方法 <registerEventsForObject:> 的事件名一致，一般使用类名
 * @param objectUid 监听的事件中，同步数据的唯一标识Id
 * @param syncBlock 同步数据后的回调
 *
 * @discussion
 * 如果重复添加监听事件，会自动移除之前的事件
 * event不能为空，objectUid可空
 * 当 objectUid 为空时，则observer会接收event的所有事件
 * 当 objectUid 不为空时，则observer只接收event事件下由objectUid对象发出的同步事件
 */
+ (void)addObserver:(id)observer event:(NSString *)event objectUid:(NSString *)objectUid syncBlock:(MWDataSyncBlock)syncBlock;

/*!
 * @brief 移除要监听的对象
 * @note  MWDataSync的监听事件是安全的，不调用removeObserver也不会造成内存泄露
 *
 * @param observer 要移除的监听对象
 * @param event    要移除监听的事件，传nil则移除所有事件
 */
+ (void)removeObserver:(id)observer event:(NSString *)event;

/*!
 * @brief 添加监听同步事件
 *
 * @param observer 监听的对象，监听事件的生命周期跟随对象
 * @param object   数据对象，不可空
 * @param syncBlock 同步数据后的回调
 *
 * @discussion
 * 如果重复添加监听事件，会自动移除之前的事件
 * 需要注意的是，这里添加的监听与object是否加入到同步事件中无关
 * 即使调用了[removeSyncObject:object]，observer仍然可以接收相关的同步事件
 * 该方法实际是从object获取event和objectUid，再调用 addObserver:event:objectUid:syncBlock: 方法
 */
+ (void)addObserver:(id)observer object:(id)object syncBlock:(MWDataSyncBlock)syncBlock;

/*!
 * @brief 移除要监听的对象
 * @note  MWDataSync的监听事件是安全的，不调用removeObserver也不会造成内存泄露
 *
 * @param observer 要移除的监听对象
 * @param object   要移除监听的数据
 */
+ (void)removeObserver:(id)observer object:(id)object;


#pragma mark - Private

/*!
 * @brief 构造方法，私有方法
 */
- (instancetype)initWithOption:(MWDataSyncOption)option;
- (instancetype)addProperty:(NSString *)property;

/*!
 * @brief 同步数据
 */
- (void)syncObject:(id)obj;


@end



