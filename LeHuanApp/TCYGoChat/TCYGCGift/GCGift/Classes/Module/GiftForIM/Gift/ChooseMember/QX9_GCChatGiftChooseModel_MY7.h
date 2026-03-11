//
//  GCChatGiftChooseModel.h
//  GCGift
//
//  Created by xqh on 2022/3/1.
//

#import <Foundation/Foundation.h>
#import <GCPublic/GCFamilyDetailModel.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatGiftChooseModel_MY7 : NSObject

@property (nonatomic, strong) GCFamilyMemberModel *member;

@property (nonatomic, assign,getter=isSelect) BOOL select;

@end

NS_ASSUME_NONNULL_END
