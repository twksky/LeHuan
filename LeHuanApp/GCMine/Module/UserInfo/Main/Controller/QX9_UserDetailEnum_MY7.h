//
//  QX9_UserDetailEnum_MY7.h
//  Pods
//
//  Created by Apple on 2024/3/26.
//

#ifndef QX9_UserDetailEnum_MY7_h
#define QX9_UserDetailEnum_MY7_h

typedef enum : NSUInteger {
    GCOtherUserInfoTypeMoment, //动态
    GCOtherUserInfoTypeMyPhoto, //照片
    GCOtherUserInfoTypeBaseInfo, //基础资料
    GCOtherUserInfoTypeAuth, //认证
    GCOtherUserInfoTypeIntroduce, //自我介绍
    
    GCOtherUserInfoTypeTag,  //标签
    GCOtherUserInfoTypeSignature, //个性签名
    GCOtherUserInfoTypeGift,  //礼物
} GCOtherUserInfoType;


typedef enum : NSUInteger {
    GCOtherMoreItemTypeRemark, //设置备注名
    GCOtherMoreItemTypeRecommand, //推荐给好友
    GCOtherMoreItemTypeCancelFocus , //取消关注
    GCOtherMoreItemTypeRemoveFans, //移除粉丝
    GCOtherMoreItemTypeReport, //举报
    GCOtherMoreItemTypeBlack, //拉黑
    
} GCOtherMoreItemType; //更多操作类型


typedef enum : NSUInteger {
    GCUserInfoTypeMoment, //动态
    GCUserInfoTypeMyPhoto, //照片
    GCUserInfoTypeBaseInfo, //基础资料
    GCUserInfoTypeAuth, //认证
    GCUserInfoTypeIntroduce, //自我介绍

    GCUserInfoTypeTag,  //标签
    GCUserInfoTypeSignature, //个性签名
    GCUserInfoTypeGift,  //礼物

} GCUserInfoType;

#endif /* QX9_UserDetailEnum_MY7_h */
