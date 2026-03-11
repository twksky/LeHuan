//
//  GCMomentBaseCellItem.m
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/19.
//

#import "TCYGCMomentBaseCellItem.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "QX9_GCMomentBaseCell_MY7.h"
#import "TCYGCMomentSyncCenter.h"
#import "NSString+YYAdd.h"
#import <MWDataSync/MWDataSync.h>
#import <GCPublic/GCUserModel.h>
#import <GCPublic/NSString+Extension.h>
#import <YYCategories/NSObject+YYAddForKVO.h>


@interface TCYGCMomentBaseCellItem () {
    GCMomentInteracViewModel *_pModel;  //点赞
    GCMomentInteracViewModel *_cModel;  //评论
    GCMomentInteracViewModel *_fModel;  //转发
}

@end

@implementation TCYGCMomentBaseCellItem

- (void)dealloc {
    [[GCMomentSyncCenter shareInstance] removeObserver:self];
    [MWDataSync removeObserver:self event:@"GCUserModel"];
    [self removeObserverBlocks];
}

/// 初始化
/// @param momentId 动态id
/// @param userId 用户ID
- (instancetype)initWithMomentId:(int64_t)momentId userId:(int64_t)userId {
    self = [super init];
    if (self) {
        self.momentId = momentId;
        self.userId = userId;
        _pModel = [GCMomentInteracViewModel new];
        _pModel.type = GCMomentInteractTypePraise;
        @weakify(self);
        _pModel.clickHandler = ^{
            @strongify(self);
            !self.praiseClickHandler ?: self.praiseClickHandler(self);
        };
        _cModel = [GCMomentInteracViewModel new];
        _cModel.type = GCMomentInteractTypeComment;
        _cModel.clickHandler = ^{
            @strongify(self);
            !self.commentClickHandler ?: self.commentClickHandler(self);
        };
        _fModel = [GCMomentInteracViewModel new];
        _fModel.type = GCMomentInteractTypeForward;
        _fModel.clickHandler = ^{
            @strongify(self);
            !self.forwardClickHandler ?: self.forwardClickHandler(self);
        };
        [[GCMomentSyncCenter shareInstance] registerObserver:self changeHandler:^(GCMomentSyncEvent event, int64_t uid, NSUInteger num, BOOL state) {
            if (uid != weak_self.momentId) {
                return;
            }
            if (event == GCMomentSyncEventPraise) {
                weak_self.praiseNum = num;
                weak_self.isPraised = state;
            } else if (event == GCMomentSyncEventComment) {
                weak_self.commentNum = num;
            }
        }];
        [MWDataSync addObserver:self event:@"GCUserModel" objectUid:@(self.userId).stringValue syncBlock:^(GCUserModel* object, NSArray<NSString *> *properties, MWDataSyncOption option) {
            if ([properties containsObject:@"liked"]) {
                weak_self.isLiked = object.liked;
            }
            if ([properties containsObject:@"avatar"]) {
                weak_self.avatarUrl = [object.avatar gc_imageUrlWithQuality:20];
            }
            if ([properties containsObject:@"nickname"]) {
                weak_self.nickName = object.nickname;
            }
        }];
    }
    return self;
}

//刷新cell
- (void)reloadCell {
    [self.cell reloadWithItem:self];
}

/// 计算cell高度
- (CGFloat)calculateCellHeight {
    CGFloat height = self.cell.frame.size.height;
    return height;
}

//点赞、评论、转发数据转换
- (NSString *)countStrWithCount:(NSUInteger)count {
    if (count <= 0) {
        return @"";
    }
    if (count < 10000) {
        return @(count).stringValue;
    }
    NSString *ret = [NSString stringWithFormat:@"%.1f万", count / 10000.0];
    return ret;
}

- (int)pageNum {
    return self.index / 20  + 1;
}

#pragma mark - Setter && Getter

- (void)setIsPraised:(BOOL)isPraised {
    _isPraised = isPraised;
    _pModel.isHighlight = isPraised;
}

- (void)setPraiseNum:(NSUInteger)praiseNum {
    _praiseNum = praiseNum;
    _pModel.countStr = [self countStrWithCount:praiseNum];
}

- (void)setCommentNum:(NSUInteger)commentNum {
    _commentNum = commentNum;
    _cModel.countStr = [self countStrWithCount:commentNum];
}

- (void)setForwardNum:(NSUInteger)forwardNum {
    _forwardNum = forwardNum;
    _fModel.countStr = [self countStrWithCount:forwardNum];
}

- (GCMomentInteracViewModel *)praiseModel {
    return _pModel;
}

- (GCMomentInteracViewModel *)commentModel {
    return _cModel;
}

- (GCMomentInteracViewModel *)forwardModel {
    return _fModel;
}

@end
