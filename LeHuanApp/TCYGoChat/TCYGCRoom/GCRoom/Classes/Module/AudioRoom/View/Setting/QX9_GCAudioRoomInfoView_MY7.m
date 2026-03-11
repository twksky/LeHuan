//
//  GCAudioRoomInfoView.m
//  GCRoom
//
//  Created by 麦迪逊 on 2022/4/2.
//

#import "QX9_GCAudioRoomInfoView_MY7.h"
#import "GCAudioRoomViewModel.h"
#import <GCPublic/GCDataSource.h>
#import "QX9_GCCreateAudioRoomImageTableViewCell_MY7.h"
#import "QX9_GCCreateAudioRoomTextTableViewCell_MY7.h"
#import "QX9_GCCreateAudioRoomModel_MY7.h"
#import "QX9_GCAudioRoomBackgroundSettingView_MY7.h"
#import "QX9_GCAudioRoomNameSettingView_MY7.h"

@interface QX9_GCAudioRoomInfoView_MY7()<UITableViewDelegate,UITableViewDataSource>

/* dataSource */
@property(nonatomic,strong)NSMutableArray *dataSource;
/* tableview */
@property(nonatomic,strong)UITableView *tableView;

/* 房间名（默认登录用户昵称） */
@property(nonatomic,copy)NSString *roomName;
/* 房间公开 */
@property(nonatomic,assign)BOOL isRoomPublic;
/* 房间背景图序号（0开始） */
@property(nonatomic,assign)NSInteger roomBgIndex;

/* viewModel */
@property(nonatomic,strong)GCAudioRoomViewModel *roomVM;
@end

@implementation QX9_GCAudioRoomInfoView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}

#pragma mark - data
/// 绑定数据
- (void)attachData:(GCAudioRoomViewModel *)data{
    self.roomVM = data;
    self.roomName = data.room.name;
    self.isRoomPublic = data.room.permission == GCRoomPermissionOpen ? YES : NO;
    self.roomBgIndex = data.room.backgroundImageId;
    // 刷新列表
    [self reloadListData];
}

// 绑定数据
-(void)bindData{
    [self.dataSource removeAllObjects];
    // 房间名
    QX9_GCCreateAudioRoomModel_MY7 *nameModel = [QX9_GCCreateAudioRoomModel_MY7 new];
    nameModel.cellType = GCCreateAudioRoomCellTypeName;
    nameModel.headerTitle = @"房间名称";
    nameModel.data = self.roomName;
    NSMutableArray *nameArr = [NSMutableArray arrayWithObject:nameModel];
    [self.dataSource addObject:nameArr];
    // 房间权限
    QX9_GCCreateAudioRoomModel_MY7 *accessModel = [QX9_GCCreateAudioRoomModel_MY7 new];
    accessModel.cellType = GCCreateAudioRoomCellTypeAccess;
    accessModel.headerTitle = @"房间权限";
    accessModel.data = self.isRoomPublic ? @"房间公开" : @"仅家族可进";//
    NSMutableArray *accessArr = [NSMutableArray arrayWithObject:accessModel];
    [self.dataSource addObject:accessArr];
    // 房间背景
    QX9_GCCreateAudioRoomModel_MY7 *imageModel = [QX9_GCCreateAudioRoomModel_MY7 new];
    imageModel.cellType = GCCreateAudioRoomCellTypeImage;
    imageModel.headerTitle = @"房间背景";
    imageModel.data = [NSString stringWithFormat:@"room_bg_%ld",(long)self.roomBgIndex];
    NSMutableArray *imageArr = [NSMutableArray arrayWithObject:imageModel];
    [self.dataSource addObject:imageArr];
}


#pragma mark - UI

-(void)configSubview{
    
    // 列表
    [self addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
}

#pragma mark - lazy
-(NSMutableArray *)dataSource{
    if (!_dataSource) {
        _dataSource = [NSMutableArray new];
    }
    return _dataSource;
}

// tableview
- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        _tableView.separatorColor = GCColor_Line;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.sectionHeaderHeight = 0.001;
        _tableView.sectionFooterHeight = 0.001;
        _tableView.showsVerticalScrollIndicator = NO;
        _tableView.tableFooterView = [UIView new];
        if (@available(iOS 11.0, *)) {
            _tableView.estimatedRowHeight = 0;
            _tableView.estimatedSectionHeaderHeight = 0;
            _tableView.estimatedSectionFooterHeight = 0;
            _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
            if (@available(iOS 15.0, *)) {
                _tableView.sectionHeaderTopPadding = 0;
            }
        }
        _tableView.bounces = NO;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        
      
    }
    return _tableView;
}

#pragma mark - tableview delegate datasource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return self.dataSource.count;
}
- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    NSMutableArray *tempArr = self.dataSource[section];
    return tempArr.count;
}
- (nonnull UITableViewCell *)tableView:(nonnull UITableView *)tableView cellForRowAtIndexPath:(nonnull NSIndexPath *)indexPath {
    NSMutableArray *tempArr = self.dataSource[indexPath.section];
    QX9_GCCreateAudioRoomModel_MY7 *model = tempArr[indexPath.row];
    switch (model.cellType) {
            // 图片
        case GCCreateAudioRoomCellTypeImage:
        {
            QX9_GCCreateAudioRoomImageTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCCreateAudioRoomImageTableViewCell_MY7.class)];
            if (!cell) {
                cell = [[QX9_GCCreateAudioRoomImageTableViewCell_MY7 alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:NSStringFromClass(QX9_GCCreateAudioRoomImageTableViewCell_MY7.class)];
            }
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.model = model;
            return cell;
        }
            break;
            
        default:
        {
            // 文本
            QX9_GCCreateAudioRoomTextTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCCreateAudioRoomTextTableViewCell_MY7.class)];
            if (!cell) {
                cell = [[QX9_GCCreateAudioRoomTextTableViewCell_MY7 alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:NSStringFromClass(QX9_GCCreateAudioRoomTextTableViewCell_MY7.class)];
            }
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.model = model;
            return cell;
        }
            break;
    }
}

//- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath {
//    return 100;
//}
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSMutableArray *tempArr = self.dataSource[indexPath.section];
    QX9_GCCreateAudioRoomModel_MY7 *model = tempArr[indexPath.row];
    if (model.cellType == GCCreateAudioRoomCellTypeImage) {
        return 100;
    }
    else{
        return 26;
    }
}
- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *view = [UIView new];
    UILabel *lab = [[UILabel alloc] initWithFrame:CGRectZero];
    lab.textColor = GCColor_Text4;
    lab.font = GCFont_Regular(11);
    [view addSubview:lab];
    [lab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.top.mas_equalTo(16);
        make.height.mas_equalTo(22);
    }];
    NSMutableArray *tempArr = self.dataSource[section];
    QX9_GCCreateAudioRoomModel_MY7 *model = [tempArr firstObject];
    lab.text = model.headerTitle;
    return view;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 48;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    NSMutableArray *tempArr = self.dataSource[indexPath.section];
    QX9_GCCreateAudioRoomModel_MY7 *model = tempArr[indexPath.row];
    switch (model.cellType) {
            // 房间名
        case GCCreateAudioRoomCellTypeName:
        {
            if ([self.delegate respondsToSelector:@selector(roomNameActionOnInfoView:)]) {
                [self.delegate roomNameActionOnInfoView:self];
            }
            
        }
            break;
            // 房间权限
        case GCCreateAudioRoomCellTypeAccess:
        {
            if ([self.delegate respondsToSelector:@selector(roomPerssionActionOnInfoView:)]) {
                [self.delegate roomPerssionActionOnInfoView:self];
            }
        }
            break;
            // 房间背景
        case GCCreateAudioRoomCellTypeImage:
        {
            if ([self.delegate respondsToSelector:@selector(roomBackgroundImageActionOnInfoView:)]) {
                [self.delegate roomBackgroundImageActionOnInfoView:self];
            }
        }
            break;
        default:
            break;
    }
}
#pragma mark - action
// 刷新列表数据
-(void)reloadListData{
    [self bindData];
    [self.tableView reloadData];
}


@end
