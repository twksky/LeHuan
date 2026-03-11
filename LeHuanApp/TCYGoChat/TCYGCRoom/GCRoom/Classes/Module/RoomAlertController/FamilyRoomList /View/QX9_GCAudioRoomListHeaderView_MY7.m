//
//  GCAudioRoomListHeaderView.m
//  AFBrowser
//
//  Created by pst on 2022/4/25.
//

#import "QX9_GCAudioRoomListHeaderView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>

@interface QX9_GCAudioRoomListHeaderView_MY7()
/* 标题 */
@property(nonatomic,strong)UILabel *titLab;
/* 刷新 */
@property(nonatomic,strong)UIButton *refreshBtn;
/* 添加 */
@property(nonatomic,strong)UIButton *addBtn;

@end

@implementation QX9_GCAudioRoomListHeaderView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}

#pragma mark - data

-(void)setIsShowRefreshBtn:(BOOL)isShowRefreshBtn{
    self.refreshBtn.hidden = !isShowRefreshBtn;
}

-(void)setIsShowAddBtn:(BOOL)isShowAddBtn{
    self.addBtn.hidden = !isShowAddBtn;
}

#pragma mark - UI

-(void)configSubview{
    // 语聊房
    [self addSubview:self.titLab];
    [self.titLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.top.mas_equalTo(16);
        make.height.mas_equalTo(22);
    }];
    // 刷新
    [self addSubview:self.refreshBtn];
    [self.refreshBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(16, 16));
        make.left.equalTo(self.titLab.mas_right).mas_offset(4);
        make.centerY.mas_equalTo(self.titLab.mas_centerY);
    }];
    // 添加
    [self addSubview:self.addBtn];
    [self.addBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(22, 22));
        make.right.mas_equalTo(-16);
        make.top.mas_equalTo(13);
    }];
}

-(UILabel *)titLab{
    if (!_titLab) {
        _titLab = [UILabel new];
        _titLab.textColor = GCColor_Text1;
        _titLab.font = GCFont_Semibold(14);
        _titLab.text = @"语聊房";
    }
    return _titLab;
}

-(UIButton *)refreshBtn{
    if (!_refreshBtn) {
        _refreshBtn = [UIButton new];
        [_refreshBtn setImage:[GCRoomModuleService imageNamed:@"room_list_refresh"] forState:0];
        [_refreshBtn mwui_setEnlargeEdgeWithLen:10];
        [_refreshBtn addTarget:self action:@selector(refreshClicked:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _refreshBtn;
}

-(UIButton *)addBtn{
    if (!_addBtn) {
        _addBtn = [UIButton new];
        [_addBtn setImage:[GCRoomModuleService imageNamed:@"room_list_right_add"] forState:0];
        [_addBtn mwui_setEnlargeEdgeWithLen:10];
        [_addBtn addTarget:self action:@selector(addClicked:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _addBtn;
}

#pragma mark - action

// 刷新
-(void)refreshClicked:(UIButton *)button{
    !self.headerViewClickActionHandler ?: self.headerViewClickActionHandler(GCAudioRoomListHeaderViewTypeRefresh);
}

// 添加
-(void)addClicked:(UIButton *)button{
    !self.headerViewClickActionHandler ?: self.headerViewClickActionHandler(GCAudioRoomListHeaderViewTypeAdd);
}
@end
