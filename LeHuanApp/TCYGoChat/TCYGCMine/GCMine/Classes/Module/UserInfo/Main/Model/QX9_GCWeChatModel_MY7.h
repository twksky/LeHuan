//
//  QX9_GCWeChatModel_MY7.h
//  GCMine
//
//  Created by Apple on 2023/5/11.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCWeChatModel_MY7 : NSObject

@property (nonatomic, assign)BOOL haveSet; // 是否有设置

@property (nonatomic, assign)int64_t targetId; // 目标UID

@property (nonatomic, strong)NSString* account; // 联系方式

@property (nonatomic, assign)int32_t nowLevel; // 当前亲密度等级

@property (nonatomic, assign)int32_t needLevel; //需要亲密度等级

@property (nonatomic, assign)BOOL phoneAuth; //是否已做手机认证

@property (nonatomic, strong)NSString *meAvatar; // 自己头像
@property (nonatomic, strong)NSString *otherAvatar; // 别人头像


@end

NS_ASSUME_NONNULL_END
