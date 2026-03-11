//
//  GCGiftMicMemberView.m
//  GCGift
//
//  Created by xqh on 2022/4/15.
//

#import "QX9_GCGiftMicMemberView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataBase.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCUserDetailModel.h>

#import <YYCategories/UIControl+YYAdd.h>


#import "QX9_GCChatGiftViewModel_MY7.h"


@interface QX9_GCGiftMicMemberView_MY7 ()

@property (nonatomic, strong) UIButton *selectAllBtn;

@property (nonatomic, strong) UIScrollView *scrollView;

@property (nonatomic, strong) QX9_GCChatGiftViewModel_MY7 *viewModel;

@end

@implementation QX9_GCGiftMicMemberView_MY7

- (instancetype)initWithFrame:(CGRect)frame withViewModel:(QX9_GCChatGiftViewModel_MY7 *)viewModel
{
    self = [super initWithFrame:frame];
    if (self) {
        _viewModel = viewModel;
        [self configSubviews];
    }
    return self;
}


- (void)configSubviews {

    UIImageView *imageV = [UIImageView new];
    [self addSubview:imageV];
    UIImage *img = [UIImage mwui_imageWithGradientColors:@[GCColorFromString(@"#FFF6E4"),GCColorFromString(@"#FFEAEF")] type:MWUIImageGradientTypeHorizontal locations:nil size:CGSizeMake(Screen_W - 12, 40) cornerRadiusArray:@[@20,@20,@20,@20]];
    imageV.image = img;
    [imageV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    
    if (self.viewModel.reciverId == 0) {
        self.viewModel.selectMembers = [NSMutableArray new];
        for (GCUserModel *user in self.viewModel.allMembers) {
            [self.viewModel.selectMembers addObject:[GCGiftMicUser modelWithUser:user]];
        }
        [self configMicMember];
    } else {
        self.viewModel.selectMembers = [NSMutableArray new];
        
        for (GCUserModel *user in self.viewModel.allMembers) {
            if (user.userId == self.viewModel.reciverId) {
                [self.viewModel.selectMembers addObject:[GCGiftMicUser modelWithUser:user]];
                break;
            }
        }
        if (self.viewModel.selectMembers.count == 0) {
            GCUserModel *reciver = [GCDatabase getUserWithId:self.viewModel.reciverId];
            if (!reciver) {
                reciver = [GCUserModel new];
                reciver.userId = self.viewModel.reciverId;
            }
            [self.viewModel.selectMembers addObject:[GCGiftMicUser modelWithUser:reciver]];
        }
        [self configSingleMember];
    }
}

///选当个用户
- (void)configSingleMember {
    UIImageView *avatarImgV = [UIImageView new];
    avatarImgV.contentMode = UIViewContentModeScaleAspectFill;
    [avatarImgV roundCornerRadius:14 borderWidth:2 borderColor:GCColor_Red];
    [self addSubview:avatarImgV];
    
    UILabel *nameLab = [UILabel new];
    nameLab.textColor = UIColor.blackColor;
    nameLab.font = GCFont_Regular(14);
    [self addSubview:nameLab];
    
    [avatarImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(10);
        make.centerY.offset(0);
        make.height.width.mas_equalTo(28);
    }];
    
    [nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(avatarImgV.mas_right).offset(6);
        make.centerY.offset(0);
    }];
    
    GCUserModel *reciver = [GCDatabase getUserWithId:self.viewModel.reciverId];
    if (!reciver) {
        reciver = [GCUserModel new];
        reciver.userId = self.viewModel.reciverId;
        __weak typeof(avatarImgV) weakI = avatarImgV;
        __weak typeof(nameLab) weakLab = nameLab;
        [[self.api makeSuccessHandler:^(MWResponseModel *response) {
            GCUserDetailModel *userDetail = response.data;
            if (userDetail.user) {
                [weakI sd_setImageWithURL:[NSURL URLWithString:[userDetail.user.avatar gc_imageUrlWithQuality:40]]];
                weakLab.text = [NSString stringWithFormat:@"送给 %@",userDetail.user.disPlayName];
            }
        }] getUserInfoDetailWithUserId:self.viewModel.reciverId access:NO];
    } else {
        [avatarImgV sd_setImageWithURL:[NSURL URLWithString:[reciver.avatar gc_imageUrlWithQuality:40]]];
        nameLab.text = [NSString stringWithFormat:@"送给 %@",reciver.disPlayName];
    }
}
///麦上用户
- (void)configMicMember {
    [self addSubview:self.scrollView];
    self.scrollView.contentSize = CGSizeMake(self.viewModel.allMembers.count * 38, 0);
    self.scrollView.showsHorizontalScrollIndicator = NO;
    self.scrollView.showsVerticalScrollIndicator = NO;
    [self addSubview:self.selectAllBtn];
    [self.scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.bottom.offset(0);
        make.right.offset(-50);
    }];
    
    [self.selectAllBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-10);
        make.height.width.mas_equalTo(30);
        make.centerY.offset(0);
    }];
    
    [self configScrollViewSubViews];
}
- (void)configScrollViewSubViews {
    
    WeakSelf(self);
    NSMutableArray *rankMember = self.viewModel.allMembers.mutableCopy;
    NSInteger allCount = rankMember.count;
    for (GCUserModel *user in rankMember.reverseObjectEnumerator) {
        allCount -= 1;
        if (user.micId == GCId_HostMic && allCount != 0) {
            [rankMember exchangeObjectAtIndex:allCount withObjectAtIndex:0];
            break;
        }
    }
    
    int idx = 0;
    for (GCUserModel *user in rankMember) {
        UIButton *btn = [[UIButton alloc] initWithFrame:CGRectMake(10 + (28 +10)*idx, 6, 28, 28)];
        [btn sd_setBackgroundImageWithURL:[NSURL URLWithString:user.avatar] forState:UIControlStateNormal];
        btn.selected = YES;
        btn.imageView.contentMode = UIViewContentModeScaleAspectFill;
        [btn roundCornerRadius:14 borderWidth:2 borderColor:GCColor_Red];
        [self.scrollView addSubview:btn];
        
        UIButton *rankBtn = [[UIButton alloc] init];
        rankBtn.userInteractionEnabled = NO;
        NSString *title = @(user.micId).stringValue;
        rankBtn.titleLabel.font = GCFont_GilroyBold(7);
        if (user.micId == GCId_HostMic) {
            title = @"主持";
            rankBtn.titleLabel.font = GCFont_Semibold(6);
        } else if (user.micId == GCId_GuestMic) {
            title = @"嘉宾";
            rankBtn.titleLabel.font = GCFont_Semibold(6);
        }
        [rankBtn setTitle:title forState:UIControlStateNormal];
        [rankBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [rankBtn setBackgroundImage:[GCGiftModuleService imageNamed:@"gift_mic_rankUnSel"] forState:UIControlStateNormal];
        [rankBtn setBackgroundImage:[GCGiftModuleService imageNamed:@"gift_mic_rankSel"] forState:UIControlStateSelected];
        rankBtn.selected = YES;
        [btn addSubview:rankBtn];
        [rankBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.offset(-1.5);
            make.centerX.offset(0);
            make.height.mas_equalTo(9);
        }];
        
        __weak typeof(rankBtn) weakranBtn = rankBtn;
        [btn setBlockForControlEvents:UIControlEventTouchUpInside block:^(UIButton *sender) {
            BOOL curSelect = sender.isSelected;
            [sender setSelected:!curSelect];
            [sender roundCornerRadius:14 borderWidth:2 borderColor:sender.isSelected ? GCColor_Red: UIColor.clearColor];
            [weakranBtn setSelected:!curSelect];
            if (!curSelect) {
                [weakself.viewModel.selectMembers addObject:[GCGiftMicUser modelWithUser:user]];
            } else {
                
                [weakself.viewModel.selectMembers enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(GCGiftMicUser *obj, NSUInteger idx, BOOL * _Nonnull stop) {
                    if (obj.userId == user.userId) {
                        [weakself.viewModel.selectMembers removeObject:obj];
                    }
                }];
            }
            [weakself checkSelectAll];
        }];
        idx ++;
    }
}

#pragma mark -

- (void)checkSelectAll {
    BOOL selectAll = YES;
    for (UIButton *btn in self.scrollView.subviews) {
        if (!btn.isSelected) {
            selectAll = NO;
        }
    }
    self.selectAllBtn.selected = selectAll;
    
    NSSortDescriptor *rank = [NSSortDescriptor sortDescriptorWithKey:@"pos" ascending:YES];
    self.viewModel.selectMembers = [[self.viewModel.selectMembers sortedArrayUsingDescriptors:@[rank]] mutableCopy];
    if (self.membersChangeHandle) self.membersChangeHandle(self.viewModel.selectMembers);
}

- (void)selectAllAction:(UIButton *)sender {
    sender.selected = !sender.isSelected;
    for (UIButton *btn in self.scrollView.subviews) {
        btn.selected = sender.isSelected;
        [btn roundCornerRadius:14 borderWidth:2 borderColor:sender.isSelected ? GCColor_Red: UIColor.clearColor];
        for (UIButton *rankBtn in btn.subviews) {
            if ([rankBtn isKindOfClass:UIButton.class]) {
                rankBtn.selected = sender.isSelected;
                [rankBtn mas_updateConstraints:^(MASConstraintMaker *make) {
                    make.bottom.offset(rankBtn.selected ? -1.5 : 0);
                }];
            }
        }
    }
    if (sender.isSelected) {
        self.viewModel.selectMembers = [NSMutableArray new];
        for (GCUserModel *user in self.viewModel.allMembers) {
            [self.viewModel.selectMembers addObject:[GCGiftMicUser modelWithUser:user]];
        }
    } else {
        [self.viewModel.selectMembers removeAllObjects];
    }
    if (self.membersChangeHandle) self.membersChangeHandle(self.viewModel.selectMembers);
}

#pragma mark -
- (UIScrollView *)scrollView {
    if (!_scrollView) {
        _scrollView = [UIScrollView new];
    }
    return _scrollView;
}


- (UIButton *)selectAllBtn {
    if (!_selectAllBtn) {
        _selectAllBtn = [UIButton new];
        [_selectAllBtn setImage:[GCGiftModuleService imageNamed:@"gift_mic_allMicUnSel"] forState:UIControlStateNormal];
        [_selectAllBtn setImage:[GCGiftModuleService imageNamed:@"gift_mic_allMicSel"] forState:UIControlStateSelected];
        [_selectAllBtn roundCornerRadius:15 borderWidth:0 borderColor:nil];
        [_selectAllBtn addTarget:self action:@selector(selectAllAction:) forControlEvents:UIControlEventTouchUpInside];
        _selectAllBtn.selected = YES;
    }
    return _selectAllBtn;
}

@end
