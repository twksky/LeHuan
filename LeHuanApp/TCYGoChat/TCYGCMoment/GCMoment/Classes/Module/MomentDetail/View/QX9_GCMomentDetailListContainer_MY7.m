//
//  GCMomentDetailListContainer.m
//  GCMoment
//
//  Created by HuanZheng on 2022/2/15.
//

#import "QX9_GCMomentDetailListContainer_MY7.h"
#import <GCPublic/GCPublic.h>
#import <YYCategories/YYCategoriesMacro.h>

@interface QX9_GCMomentDetailListContainer_MY7 ()

@end

@implementation QX9_GCMomentDetailListContainer_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self addSubview:self.topBar];
        [self.topBar mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.left.right.mas_equalTo(0);
            make.height.mas_equalTo(40);
        }];
        [self addSubview:self.praiseListView];
        [self.praiseListView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(40);
            make.left.bottom.right.mas_equalTo(0);
        }];
        [self addSubview:self.commentListView];
        [self.commentListView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(40);
            make.left.bottom.right.mas_equalTo(0);
        }];
    }
    return self;
}

/// 刷新数据
- (void)refreshData {
    [self.commentListView refreshData];
    [self.praiseListView refreshData];
}

/// 设置评论表和点赞表能否滚动
- (void)setSubViewCanScroll:(BOOL)canScroll {
    self.commentListView.canScroll = canScroll;
    self.praiseListView.canScroll = canScroll;
}

/// 主动选择tab
- (void)setSelectIndex:(NSInteger)index {
    if (index < 0 || index > 1) {
        return;
    }
    [self.topBar setSelectIndex:index];
    if (index == 0) {
        self.praiseListView.hidden = YES;
        self.commentListView.hidden = NO;
    } else {
        self.praiseListView.hidden = NO;
        self.commentListView.hidden = YES;
    }
}

#pragma mark - Getter && Setter

- (QX9_GCMomentDetailTabBar_MY7 *)topBar {
    if (!_topBar) {
        _topBar = [[QX9_GCMomentDetailTabBar_MY7 alloc] init];
        @weakify(self);
        _topBar.tabSelectHandler = ^(NSUInteger selectIndex) {
            @strongify(self);
            if (selectIndex == 0) {
                self.praiseListView.hidden = YES;
                self.commentListView.hidden = NO;
            } else {
                self.praiseListView.hidden = NO;
                self.commentListView.hidden = YES;
            }
        };
    }
    return _topBar;
}

- (QX9_GCMomentPraiseListView_MY7 *)praiseListView {
    if (!_praiseListView) {
        _praiseListView = [[QX9_GCMomentPraiseListView_MY7 alloc] initWithFrame:CGRectZero];
        _praiseListView.hidden = YES;
    }
    return _praiseListView;
}

- (QX9_GCMomentCommentListView_MY7 *)commentListView {
    if (!_commentListView) {
        _commentListView = [[QX9_GCMomentCommentListView_MY7 alloc] initWithFrame:CGRectZero];
    }
    return _commentListView;
}

- (void)setMomentId:(int64_t)momentId {
    _momentId = momentId;
    self.praiseListView.momentId = momentId;
    self.commentListView.momentId = momentId;
}

- (void)setUserId:(int64_t)userId {
    _userId = userId;
    self.praiseListView.userId = userId;
    self.commentListView.userId = userId;
}

@end
