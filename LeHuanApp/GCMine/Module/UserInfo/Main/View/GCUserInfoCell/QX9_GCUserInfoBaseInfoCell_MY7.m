//
//  GCUserInfoBaseInfoCell.m
//  GCMine
//
//  Created by Yufei on 2022/1/18.
//

#import "QX9_GCUserInfoBaseInfoCell_MY7.h"
#import "GCPublic.h"




/// 基础资料的 内容项
@interface GCUserInfoBaseInfoItemView : UIButton

/// 展开点击
@property (nonatomic, copy) void(^expandBlk)(void);
/// 设置内容
/// @param title 标题
/// @param content 文字
- (void)setTitle:(NSString *)title content:(NSString *)content;

/// 展开按钮文字
/// @param title 展开标题
- (void)setExpandTitle:(NSString *)title;

@end

@interface GCUserInfoBaseInfoItemView ()
/// 标题
@property (nonatomic, strong) UILabel * titleLab;

/// 内容
@property (nonatomic, strong) UILabel * contentLab;

/// 展开图标
@property (nonatomic, strong) UIImageView * iconImgV;
@end

@implementation GCUserInfoBaseInfoItemView

#pragma mark-
/// 设置内容
/// @param title 标题
/// @param content 文字
- (void)setTitle:(NSString *)title content:(NSString *)content {
    self.titleLab.text = title;
    self.contentLab.text =  [NSString stringWithFormat:@"%@",content];
    
    self.contentLab.hidden = NO;
    self.iconImgV.hidden = YES;
}

/// 展开按钮文字
/// @param title 展开标题
- (void)setExpandTitle:(NSString *)title {
    self.titleLab.text = title;
    self.titleLab.font = Fnt(11);
    self.titleLab.textColor = GCColor_Text4;
    
    self.contentLab.hidden = YES;
    self.iconImgV.hidden = NO;
}

#pragma mark- init
- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupView];
    }
    return self;
}

- (instancetype)init {
    if (self = [super init]) {
        [self setupView];
    }
    return self;
}

#pragma mark- UI
//初始化视图
- (void)setupView {
    [self addSubview:self.titleLab];
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(10);
        make.centerY.offset(0);
        make.width.mas_equalTo(38);
    }];
    
    [self addSubview:self.contentLab];
    [self.contentLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.titleLab.mas_right).offset(2);
        make.centerY.offset(0);
        make.right.mas_lessThanOrEqualTo(-5);
    }];
    
    [self addSubview:self.iconImgV];
    [self.iconImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.mas_equalTo(12);
        make.right.offset(-10);
        make.centerY.offset(0);
    }];
    self.iconImgV.hidden = YES;
    
    self.layer.cornerRadius = 16;
    self.clipsToBounds = YES;
    self.layer.borderColor = Color(@"#F2F2F2").CGColor;
    self.layer.borderWidth = 1.0f;
    
    self.backgroundColor = [UIColor whiteColor];
    
    [self addTarget:self action:@selector(clickAction) forControlEvents:UIControlEventTouchUpInside];
}

#pragma mark- Event
- (void)clickAction {
    !self.expandBlk?:self.expandBlk();
}

#pragma mark- Getting
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.textColor = Color(@"#000000");
        _titleLab.font = Fnt(11);

    }
    return _titleLab;
}


- (UILabel *)contentLab {
    if (!_contentLab) {
        _contentLab = [[UILabel alloc] init];
        _contentLab.textColor = Color(@"#575757");
        _contentLab.font = Fnt(11);
    }
    return _contentLab;
}


- (UIImageView *)iconImgV {
    if (!_iconImgV) {
        _iconImgV = [[UIImageView alloc] init];
        _iconImgV.image = [UIImage imageNamed:@"userInfoDownArrow"];
        _iconImgV.userInteractionEnabled = YES;
    }
    return _iconImgV;
}



@end

#pragma mark- >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
@interface QX9_GCUserInfoBaseInfoCell_MY7 ()

/// 是否展开
@property (nonatomic, assign) BOOL isExpand;
//数据
@property (nonatomic, strong) TAUserModel *  data;

/// 标题
@property (nonatomic, copy) NSString * title;

@end


@implementation QX9_GCUserInfoBaseInfoCell_MY7


/// 组装基础资料展示数据
/// @param userInfo 用户信息
+ (NSMutableArray *)getBaseInfoArrWithUserInfo:(TAUserModel *)userInfo {
    
    BOOL isSelf = (MWCache.user.userId == userInfo.userId)?YES:NO;
    
    NSMutableArray * itemArr = [NSMutableArray array];
    if (userInfo.emotionStatus) {
        [itemArr addObject:@{@"title":@"婚姻",@"value":[userInfo getEmotionStr]}];
    }
    if (userInfo.height > 0) {
        [itemArr addObject:@{@"title":@"身高",@"value": [NSString stringWithFormat:@"%dcm",userInfo.height]}];
    }
    if (userInfo.weight > 0) {
        [itemArr addObject:@{@"title":@"体重",@"value": [NSString stringWithFormat:@"%dkg",userInfo.weight]}];
    }
    if (userInfo.loc.city.length && !isSelf) {
        
        [itemArr addObject:@{@"title":@"所在地",@"value":userInfo.loc.city}];
    }
    
   
    if (isSelf) { //所在地
        
       BOOL localOpen = [QX9_GCPermission_MY7 authorizationStatusWithType:GCPermissionType_Location];
        
        NSString *province = [NSString gc_subStringWithFullString:MWCache.province LastString:@"省"];
        NSString *city = [NSString gc_subStringWithFullString:MWCache.city LastString:@"市"];
        GCSettingModel *model = MWCache.userSetting;
        BOOL needShow = YES;
        if (model.privacy) {
            needShow = !model.privacy.hideDistance;
        }
        if (localOpen && city.length) {
            //只要显示城市
            if (needShow) {
                [itemArr addObject:@{@"title":@"所在地",@"value":city}];
            }
            
        } else {
            
            if (userInfo.loc.city.length && needShow) {
                [itemArr addObject:@{@"title":@"所在地",@"value":userInfo.loc.city}];
            }
        }
        
    }
    
    if (userInfo.educationType != GCEducationTypeNone) {
        [itemArr addObject:@{@"title":@"学历",@"value":[userInfo getEduStr]}];
    }
    if (userInfo.incomeLevel != GCIncomeLevel_None) {
        [itemArr addObject:@{@"title":@"年收入",@"value":[userInfo getIncomeStr]}];
    }
    if (userInfo.profession.length) {
        NSString *profession = userInfo.profession;
        if ([profession containsString:@"-"]) {
            NSArray *tempArr = [userInfo.profession componentsSeparatedByString:@"-"];
            if (tempArr.count == 2) {
                profession = tempArr[1];
                if ([profession isEqualToString:@"不限"]) {
                    profession = tempArr[0];
                }
            }
        }
        [itemArr addObject:@{@"title":@"职业",@"value":profession}];
    }
    if (userInfo.school.length) {
        [itemArr addObject:@{@"title":@"学校",@"value":userInfo.school}];
    }
    
    if (userInfo.hometown.length) {
        NSString * showCityStr = userInfo.hometown;
        NSArray <NSString *> * citys = [userInfo.hometown componentsSeparatedByString:@"-"];
        if (citys.count == 2) {
            if ([citys[0] isEqualToString:citys[1]]) {
                showCityStr = citys[0];
            }
        }
        [itemArr addObject:@{@"title":@"家乡",@"value":showCityStr}];
    }
    if (userInfo.housingType != GCHousingType_None) {
        [itemArr addObject:@{@"title":@"居住",@"value":[userInfo getHousingStr]}];
    }
    if (userInfo.houseType != GCHousingType_None) {
        [itemArr addObject:@{@"title":@"购房",@"value":[userInfo getHouseStr]}];
    }
    if (userInfo.carType != GCPersonCarType_None) {
        [itemArr addObject:@{@"title":@"购车",@"value":[userInfo getCarStr]}];
    }
    
    return itemArr;
}

- (void)setCellData:(TAUserModel *)userInfo title:(NSString *)title {
    _title = title;
    _data = userInfo;
    self.titleLab.text  = title;
    
    for (UIView * subView in self.cornerView.subviews) {
        if ([subView isKindOfClass:[GCUserInfoBaseInfoItemView class]]) {
            [subView removeFromSuperview];
        }
    }

    /**
     情感状态＞身高＞体重＞所在地＞学历＞年收入＞职业＞
     毕业院校＞家乡＞居住情况＞是否购房＞是否购车。若未完善则不展示
     */
    
    __weak typeof(self) weakSelf = self;
    NSMutableArray * itemArr = [[self class] getBaseInfoArrWithUserInfo:userInfo];
   
    //大于三行显示
    NSInteger numOfLine = 3; //一行多少个
    CGFloat leftSpace = 16;

    CGFloat betweenXSpace = 6;
    CGFloat betweenYSpace = 6;
    CGFloat bottomSpace = 30;
    CGFloat offsetX = 18;
    CGFloat containerW = Screen_W - offsetX*2;
    CGFloat btnW = floor((containerW - 2*leftSpace - (numOfLine - 1)*betweenXSpace)/numOfLine);
    CGFloat btnH = 32;
    
    NSInteger numOfMaxFold = numOfLine*3; //折叠最大显示数量
    BOOL needShowExpand = (itemArr.count > numOfMaxFold)?YES:NO;
    //当前显示数量
    NSInteger currShowNum = needShowExpand?(self.isExpand?itemArr.count:numOfMaxFold):itemArr.count;
    BOOL isShowExpand = (needShowExpand && !self.isExpand)?YES:NO;
    
    GCUserInfoBaseInfoItemView * lastBtn = nil;
    for (int i = 0;i < currShowNum; i ++) {
        //行
        int rowNum = i/numOfLine;//((i+1)%numOfLine == 0 && (i+1)/numOfLine != 0)?i/numOfLine:i/numOfLine+1;
        //列
        int lineNum = i%numOfLine;
        
        NSDictionary * item = itemArr[i];
        
        GCUserInfoBaseInfoItemView * itemBtn = [[GCUserInfoBaseInfoItemView alloc] init];
        
        if (isShowExpand && i == currShowNum - 1) {
            [itemBtn setExpandTitle:@"展开"];
            [itemBtn setExpandBlk:^{
                weakSelf.isExpand = YES;
                [weakSelf setCellData:weakSelf.data title:title];
                [weakSelf.tableView reloadData];
            }];
           
        } else {
            [itemBtn setTitle:item[@"title"] content:item[@"value"]];
        }
       
        
        [self.cornerView addSubview:itemBtn];
        
        [itemBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            
            //x
            make.left.mas_equalTo((btnW + betweenXSpace)*lineNum + leftSpace);
            
            //y
            make.top.equalTo(self.titleLab.mas_bottom).offset((btnH + betweenYSpace)*rowNum + 12);
            
            make.height.mas_equalTo(btnH);
            make.width.mas_equalTo(btnW);

            if (i == currShowNum- 1) {
                make.bottom.offset(-bottomSpace);
            }
        }];
        if (i == currShowNum - 1) {
            lastBtn = itemBtn;
        }
    }
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
    }
    return self;
}

#pragma mark- Getting
- (UITableView *)tableView {
    id view = [self superview];
    while (view && [view isKindOfClass:[UITableView class]] == NO) {
        
        view = [view superview];
        
    }
    UITableView *tableView = (UITableView *)view;
    return tableView;
}

@end
