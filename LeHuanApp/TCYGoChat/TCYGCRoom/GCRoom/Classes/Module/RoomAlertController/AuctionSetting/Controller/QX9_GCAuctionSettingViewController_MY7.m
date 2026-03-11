//
//  GCAuctionSettingViewController.m
//  Pods
//
//  Created by HuanZheng on 2022/6/17.
//

#import "QX9_GCAuctionSettingViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCAuctionGiftListView_MY7.h"
#import "QX9_GCAuctionTagListView_MY7.h"
#import "TCYGCCommonDatabase.h"
#import "UITextField+AFModule.h"
#import "AFTextModule.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "IQKeyboardManager.h"
#import "QX9_GCAuctionSettingModel_MY7.h"
#import "TCYGCApi+Room.h"

@interface QX9_GCAuctionSettingViewController_MY7 ()<UITextFieldDelegate>
//大标题
@property (nonatomic, strong) UILabel *titleLabel;
//物品标题
@property (nonatomic, strong) UILabel *productLabel;
//物品选择view
@property (nonatomic, strong) QX9_GCAuctionTagListView_MY7 *productSelectView;
//有效期标题
@property (nonatomic, strong) UILabel *validDateLabel;
//有效期选择view
@property (nonatomic, strong) QX9_GCAuctionTagListView_MY7 *validDateSelectView;
//礼物标题
@property (nonatomic, strong) UILabel *giftLabel;
//礼物选择View
@property (nonatomic, strong) QX9_GCAuctionGiftListView_MY7 *giftSelectView;
//确定按钮
@property (nonatomic, strong) UIButton *ensureBtn;
//自定义关系文本输入框
@property (nonatomic, strong) UITextField *textInputField;
/// 关闭按钮
@property (nonatomic, strong) UIButton *closeBtn;
//上个选中的商品index
@property (nonatomic, assign) NSInteger lastdProductIndex;
//设置参数
@property (nonatomic, strong) QX9_GCAuctionSettingModel_MY7 *reqModel;
@end

@implementation QX9_GCAuctionSettingViewController_MY7

- (void)dealloc {
    
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    [self bindData];
}

/// view初始化和布局
- (void)setupViews {
    [self.view addSubview:self.titleLabel];
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.top.mas_equalTo(12);
        make.height.mas_equalTo(22);
    }];
    [self.view addSubview:self.closeBtn];
    [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(30, 30));
        make.top.mas_equalTo(8);
        make.right.mas_equalTo(-8);
    }];
    [self.view addSubview:self.productLabel];
    [self.productLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.top.mas_equalTo(44);
        make.height.mas_equalTo(22);
    }];
    [self.view addSubview:self.productSelectView];
    [self.productSelectView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(70);
        make.height.mas_equalTo(32);
        make.left.mas_equalTo(12);
        make.right.mas_equalTo(0);
    }];
    [self.view addSubview:self.textInputField];
    [self.textInputField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(70);
        make.height.mas_equalTo(32);
        make.left.mas_equalTo(12);
        make.width.mas_equalTo(60);
    }];
    [self.view addSubview:self.validDateLabel];
    [self.validDateLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.top.mas_equalTo(116);
        make.height.mas_equalTo(22);
    }];
    [self.view addSubview:self.validDateSelectView];
    [self.validDateSelectView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(142);
        make.height.mas_equalTo(32);
        make.left.mas_equalTo(12);
        make.right.mas_equalTo(0);
    }];
    [self.view addSubview:self.giftLabel];
    [self.giftLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.top.mas_equalTo(188);
        make.height.mas_equalTo(22);
    }];
    [self.view addSubview:self.giftSelectView];
    [self.giftSelectView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.giftLabel.mas_bottom).offset(4);
        make.height.mas_equalTo(85);
        make.left.mas_equalTo(12);
        make.right.mas_equalTo(0);
    }];
    [self.view addSubview:self.ensureBtn];
    [self.ensureBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(12);
        make.right.mas_equalTo(-12);
        make.height.mas_equalTo(44);
        make.top.equalTo(self.giftSelectView.mas_bottom).offset(22);
    }];
}

/// 数据初始化和绑定
- (void)bindData {
    IQKeyboardManager.sharedManager.enable = NO;
    IQKeyboardManager.sharedManager.shouldResignOnTouchOutside = YES;
    self.reqModel = [[QX9_GCAuctionSettingModel_MY7 alloc] init];
    self.reqModel.roomId = self.roomId;
    self.reqModel.relation = @"对象";
    self.reqModel.day = 1;
    
    [self getReserveGift];
}

/// 设置数据
/// @param giftIds 礼物id数组
- (void)setupDataWithGiftIds:(NSArray<NSNumber *> *)giftIds {
    //商品
    NSArray *products = @[@"自定义",@"对象",@"小跟班",@"蓝颜",@"BOSS",@"兄弟",@"死党",@"闺蜜",@"冠名",@"师父",@"徒弟"];
    NSMutableArray *productItems = [NSMutableArray array];
    [products enumerateObjectsUsingBlock:^(id  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        @weakify(self);
        QX9_GCAuctionTagCellItem_MY7 *item = [[QX9_GCAuctionTagCellItem_MY7 alloc] initWithText:obj font:GCFont_Regular(12) isSelected:NO didSelectHandler:^(QX9_GCAuctionTagCellItem_MY7 * _Nonnull item) {
            @strongify(self);
            if (idx == 0) {
                [self.textInputField becomeFirstResponder];
            } else {
                self.lastdProductIndex = idx;
                self.reqModel.relation = item.text;
            }
        }];
        item.isSelected = idx == 1;
        [productItems addObject:item];
    }];
    self.lastdProductIndex = 1;
    [self.productSelectView reloadWithDataSource:productItems];
    //有效期
    NSArray *validDates = @[@"1天",@"3天",@"7天",@"15天",@"30天"];
    NSMutableArray *validDateItems = [NSMutableArray array];
    [validDates enumerateObjectsUsingBlock:^(id  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        @weakify(self);
        QX9_GCAuctionTagCellItem_MY7 *item = [[QX9_GCAuctionTagCellItem_MY7 alloc] initWithText:obj font:GCFont_Regular(12) isSelected:idx == 0 didSelectHandler:^(QX9_GCAuctionTagCellItem_MY7 * _Nonnull item) {
            @strongify(self);
            NSArray *days = @[@1,@3,@7,@15,@30];
            if (idx >= days.count) {
                return;
            }
            self.reqModel.day = ((NSNumber *)days[idx]).intValue;
        }];
        [validDateItems addObject:item];
    }];
    [self.validDateSelectView reloadWithDataSource:validDateItems];
    
    //礼物
    NSMutableArray *giftItems = [NSMutableArray array];
    [giftIds enumerateObjectsUsingBlock:^(NSNumber *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        GCGiftModel *model = [GCCommonDatabase getGiftWithGid:obj.longLongValue];
        QX9_GCAuctionGiftCellItem_MY7 *item = QX9_GCAuctionGiftCellItem_MY7.new;
        item.iconUrl = model.staticSrc;
        item.name = model.name;
        item.coinNum = @(model.coin / 100).stringValue;
        if (idx == 0) {
            item.isSelected = YES;
            self.reqModel.giftId = model.gId;
        }
        @weakify(self);
        item.didSelectHandler = ^(QX9_GCAuctionGiftCellItem_MY7 * _Nonnull item) {
            @strongify(self);
            self.reqModel.giftId = model.gId;
        };
        [giftItems addObject:item];
    }];
    [self.giftSelectView reloadWithDataSource:giftItems];
}

/// 获取底价礼物列表
- (void)getReserveGift {
    @weakify(self);
    [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        NSArray *giftIds = [response.data objectForKey:@"giftId"];
        if ([giftIds isKindOfClass:NSArray.class]) {
            [self setupDataWithGiftIds:giftIds];
            [self.view setPageStateWithResponseCode:response.code hasData:YES userInfo:nil];
        } else {
            MWToast.show(@"返回数据异常");
            [self.view setPageStateWithResponseCode:response.code hasData:NO userInfo:nil];
        }
      
    }] makeFailureHandler:^(MWResponseModel *response) {
        @strongify(self);
        [self.view setPageStateWithResponseCode:response.code hasData:NO userInfo:nil];
    }] getAuctionReserveGiftList];
}

#pragma mark - Action

/// 确定事件
- (void)ensureAction {
    @weakify(self);
    [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        !self.settingSuccessHandler ?: self.settingSuccessHandler(self.reqModel);
    }] makeFailureHandler:^(MWResponseModel *response) {
        MWToast.show(response.msg);
    }] updateAuctionReserveGift:[self.reqModel yy_modelToJSONObject]];
}

/// 关闭按钮
- (void)closeAction {
    !self.closeHandler ?: self.closeHandler();
}

#pragma mark - MWPageStateDelegate
- (void)pageView:(UIView *)pageView btnActionForPageState:(MWPageState)state {
    switch (state) {
        case MWPageStateFailed:
        case MWPageStateNetworkUnreachable:
        case MWPageStateServiceUnreachable:
            [self getReserveGift];
            break;
            
        default:
            break;
    }
}

#pragma mark - UITextFieldDelegate

- (void)textFieldDidBeginEditing:(UITextField *)textField {
    self.textInputField.hidden = NO;
    self.productSelectView.userInteractionEnabled = NO;
    QX9_GCAuctionTagCellItem_MY7 *item = self.productSelectView.dataSource.firstObject;
    item.text = textField.text;
    CGFloat width = MAX((item.cellSize.width+8), 60);
    item.cellSize = CGSizeMake(width, item.cellSize.height);
    [self.productSelectView reload];
    [self.textInputField mas_updateConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(width);
    }];
}

- (void)textFieldDidEndEditing:(UITextField *)textField {
    self.textInputField.hidden = YES;
    self.productSelectView.userInteractionEnabled = YES;
    QX9_GCAuctionTagCellItem_MY7 *item = self.productSelectView.dataSource.firstObject;
    if (self.textInputField.text.length) {
        item.text = self.textInputField.text;
        item.isSelected = YES;
        self.reqModel.relation = item.text;
    } else {
        item.text = @"自定义";
        item.isSelected = NO;
        QX9_GCAuctionTagCellItem_MY7 *lastItem = [self.productSelectView.dataSource objectAtIndex:self.lastdProductIndex];
        lastItem.isSelected = YES;
        self.reqModel.relation = lastItem.text;
    }
   
    [self.productSelectView reload];
}

- (void)textFieldDidChange:(UITextField *)textField {
    UITextRange *selectedRange = textField.markedTextRange;
    UITextPosition *position = [textField positionFromPosition:selectedRange.start offset:0];
    if (selectedRange && position) {
        return;
    }
    NSString *text = textField.text;
    // 刷新
    QX9_GCAuctionTagCellItem_MY7 *item = self.productSelectView.dataSource.firstObject;
    item.text = text;
    CGFloat width = MAX((item.cellSize.width + 8), 60);
    item.cellSize = CGSizeMake(width, item.cellSize.height);
    [self.productSelectView reload];
    [self.textInputField mas_updateConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(width);
    }];
}

#pragma mark - Getter

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.text = @"设置底价";
        _titleLabel.font = GCFont_Semibold(16);
        _titleLabel.textColor = GCColor_Text1;
        _titleLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _titleLabel;
}

- (UILabel *)productLabel {
    if (!_productLabel) {
        _productLabel = [[UILabel alloc] init];
        _productLabel.font = GCFont_Regular(11);
        _productLabel.textColor = GCColor_Text4;
        _productLabel.textAlignment = NSTextAlignmentLeft;
        _productLabel.text = @"拍拍内容";
    }
    return _productLabel;
}

- (QX9_GCAuctionTagListView_MY7 *)productSelectView {
    if (!_productSelectView) {
        _productSelectView = [[QX9_GCAuctionTagListView_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 28)];
    }
    return _productSelectView;
}

- (UILabel *)validDateLabel {
    if (!_validDateLabel) {
        _validDateLabel = [[UILabel alloc] init];
        _validDateLabel.font = GCFont_Regular(11);
        _validDateLabel.textColor = GCColor_Text4;
        _validDateLabel.textAlignment = NSTextAlignmentLeft;
        _validDateLabel.text = @"有效期";
    }
    return _validDateLabel;
}

- (QX9_GCAuctionTagListView_MY7 *)validDateSelectView {
    if (!_validDateSelectView) {
        _validDateSelectView = [[QX9_GCAuctionTagListView_MY7 alloc] init];
    }
    return _validDateSelectView;
}

- (UILabel *)giftLabel {
    if (!_giftLabel) {
        _giftLabel = [[UILabel alloc] init];
        _giftLabel.font = GCFont_Regular(11);
        _giftLabel.textColor = GCColor_Text4;
        _giftLabel.textAlignment = NSTextAlignmentLeft;
        _giftLabel.text = @"底价礼物";
    }
    return _giftLabel;
}

- (QX9_GCAuctionGiftListView_MY7 *)giftSelectView {
    if (!_giftSelectView) {
        _giftSelectView = [[QX9_GCAuctionGiftListView_MY7 alloc] init];
    }
    return _giftSelectView;
}

- (UIButton *)ensureBtn {
    if (!_ensureBtn) {
        _ensureBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_ensureBtn setTitle:@"保存并开始拍拍" forState:UIControlStateNormal];
        [_ensureBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _ensureBtn.titleLabel.font = GCFont_Regular(16);
        _ensureBtn.backgroundColor = GCColor_Red;
        _ensureBtn.layer.cornerRadius = 10.0f;
        [_ensureBtn addTarget:self action:@selector(ensureAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _ensureBtn;
}

- (UITextField *)textInputField {
    if (!_textInputField) {
        UITextField *field = [[UITextField alloc] init];
        field.backgroundColor = GCColorFromString(@"#FFFFFF");
        field.layer.masksToBounds = YES;
        field.layer.cornerRadius = 8;
        field.layer.borderColor = GCColor_Red.CGColor;
        field.layer.borderWidth = 2;
        field.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 6, 32)];
        field.leftViewMode = UITextFieldViewModeAlways;
        field.font = GCFont_Regular(12);
        field.textColor = GCColor_Text1;
        field.hidden = YES;
        field.module.maxLenght = 6;
        field.module.restrictOption = AFInputRestrictionOptionNotSpace;
        field.tintColor = GCColor_Red;
        field.delegate = self;
        [field addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
        _textInputField = field;
    }
    return _textInputField;
}

- (UIButton *)closeBtn {
    if (!_closeBtn) {
        _closeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_closeBtn setImage:[GCModuleService imageNamed:@"payClose"] forState:UIControlStateNormal];
        [_closeBtn setImageEdgeInsets:UIEdgeInsetsMake(4, 4, 4, 4)];
        [_closeBtn addTarget:self action:@selector(closeAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _closeBtn;
}

@end
