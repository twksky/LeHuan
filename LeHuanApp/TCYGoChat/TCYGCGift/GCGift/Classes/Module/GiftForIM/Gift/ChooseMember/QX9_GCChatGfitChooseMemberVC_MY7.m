//
//  GCChatGfitChooseMemberVC.m
//  GCGift
//
//  Created by xqh on 2022/3/1.
//

#import "QX9_GCChatGfitChooseMemberVC_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCChatGiftChooseCell_MY7.h"


@interface QX9_GCChatGfitChooseMemberVC_MY7 ()<UITextFieldDelegate>
//搜索框
@property (nonatomic, strong) UITextField *searchTextField;

///当前展示datas
@property (nonatomic, strong) NSMutableArray *dataSource;

///男神
@property (nonatomic, strong) UIButton *maleBtn;
///女神
@property (nonatomic, strong) UIButton *femaleBtn;
///所有男/女神
@property (nonatomic, strong) UIButton *selectAllBtn;
///确认
@property (nonatomic, strong) UIButton *doneBtn;

@property (nonatomic, assign) GCGenderType nowGender;
@end

@implementation QX9_GCChatGfitChooseMemberVC_MY7




- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    self.title = @"选择送礼对象";
    self.view.backgroundColor = UIColor.whiteColor;
    
    
    [self configSearchView];
    [self configTopView];
    [self configBottomView];
    
    self.tableView.rowHeight = 68;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.backgroundColor = UIColor.whiteColor;
    [self.tableView registerClass:QX9_GCChatGiftChooseCell_MY7.class forCellReuseIdentifier:@"GCChatGiftChooseCell"];
    self.tableView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(88 + NaviBar_H);
        make.left.right.offset(0);
        make.bottom.offset(-46 - SafeArea_H);
    }];

    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapBg)];
    tap.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tap];
    
    self.nowGender = GCGenderTypeFemale;
    [self loadDataWithGender:GCGenderTypeFemale];
    
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
}


- (void)configSearchView {
    [self.view addSubview:self.searchTextField];
    [self.searchTextField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(NaviBar_H + 4);
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.height.mas_equalTo(36);
    }];

}

- (void)configTopView {
    UIView *topBg = [[UIView alloc] initWithFrame:CGRectMake(0, NaviBar_H + 44, Screen_W, 44)];
    [self.view insertSubview:topBg atIndex:0];
    [topBg addSubview:self.femaleBtn];
    [self.femaleBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.centerY.offset(0);
        make.width.mas_equalTo(40);
        make.height.mas_equalTo(20);
    }];
    
    [topBg addSubview:self.maleBtn];
    [self.maleBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.femaleBtn.mas_right).offset(8);
        make.centerY.offset(0);
        make.width.mas_equalTo(40);
        make.height.mas_equalTo(20);
    }];

}

- (void)configBottomView {
    [self.view addSubview:self.doneBtn];
    [self.doneBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.bottom.offset(-6-SafeArea_H);
        make.width.mas_equalTo(80);
        make.height.mas_equalTo(34);
    }];
    
    [self.view addSubview:self.selectAllBtn];
    [self.selectAllBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.centerY.equalTo(self.doneBtn.mas_centerY);
        make.width.mas_greaterThanOrEqualTo(92);
        make.height.mas_equalTo(34);
    }];
}

#pragma mark - textfield
- (void)textFieldDidBeginEditing:(UITextField *)textField {
    [self loadDataWithKeyword:textField.text];
    [self.selectAllBtn setTitle:@"全选" forState:UIControlStateNormal];
    [self.tableView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H + 44);
        make.left.right.offset(0);
        make.bottom.offset(-46 - SafeArea_H);
    }];
}
- (void)textFieldDidEndEditing:(UITextField *)textField {
    if (!textField.text.length) {
        [self.selectAllBtn setTitle:self.nowGender == GCGenderTypeMale ? @"所有男神" : @"所有女神" forState:UIControlStateNormal];
        [self loadDataWithGender:self.nowGender];
        [self.tableView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(88 + NaviBar_H);
            make.left.right.offset(0);
            make.bottom.offset(-46 - SafeArea_H);
        }];
    }
}

- (void)textFieldDidChange:(UITextField *)textField {
    UITextRange *selectedRange = textField.markedTextRange;
    UITextPosition *position = [textField positionFromPosition:selectedRange.start offset:0];
    if (selectedRange && position) {
        return;
    }
    [self loadDataWithKeyword:textField.text];
}

#pragma mark - data
- (void)loadDataWithGender:(GCGenderType)type {
    NSMutableArray *array = [NSMutableArray new];
    [self.allMembers enumerateObjectsUsingBlock:^(QX9_GCChatGiftChooseModel_MY7 *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.member.info.gender == type) {
            [array addObject:obj];
        }
    }];
    self.dataSource = array.mutableCopy;
    [self.tableView reloadData];
    [self checkSelectAll];
}

- (void)loadDataWithKeyword:(NSString *)keyword {
    NSMutableArray *array = [NSMutableArray new];
    [self.allMembers enumerateObjectsUsingBlock:^(QX9_GCChatGiftChooseModel_MY7 *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if ([obj.member.info.nickname containsString:keyword]) {
            [array addObject:obj];
        }
    }];
    self.dataSource = array.mutableCopy;
    [self.tableView reloadData];
    [self checkSelectAll];
}


- (void)checkSelectAll {
    __block BOOL allSelect = YES;
    [self.dataSource enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(QX9_GCChatGiftChooseModel_MY7 * obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (!obj.isSelect) {
            *stop = YES;
            allSelect = NO;
        }
    }];
    if (!self.dataSource.count) allSelect = NO;
    self.selectAllBtn.selected = allSelect;
    
    __block int allCount = 0;
    [self.allMembers enumerateObjectsUsingBlock:^(QX9_GCChatGiftChooseModel_MY7 * obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.isSelect) allCount ++;
    }];
    
    [self.doneBtn setTitle:[NSString stringWithFormat:@"确定(%d)",allCount] forState:UIControlStateNormal];
}

#pragma mark - action

- (void)maleAction:(UIButton *)sender {
    sender.selected = !sender.isSelected;
    self.femaleBtn.selected = !sender.isSelected;
    [self.selectAllBtn setTitle:@"所有男神" forState:UIControlStateNormal];
    self.nowGender = GCGenderTypeMale;

    [self loadDataWithGender:GCGenderTypeMale];
}

- (void)femaleAction:(UIButton *)sender {
    sender.selected = !sender.isSelected;
    self.maleBtn.selected = !sender.isSelected;
    [self.selectAllBtn setTitle:@"所有女神" forState:UIControlStateNormal];
    self.nowGender = GCGenderTypeFemale;

    [self loadDataWithGender:GCGenderTypeFemale];
    
}

- (void)selectAllAction:(UIButton *)sender {
    sender.selected = !sender.isSelected;
    [self.dataSource enumerateObjectsUsingBlock:^(QX9_GCChatGiftChooseModel_MY7 * obj, NSUInteger idx, BOOL * _Nonnull stop) {
        obj.select = sender.isSelected;
    }];
    [self checkSelectAll];
}

- (void)done:(UIButton *)sender {
    
    if (self.selectMembersHandle) {
        NSMutableArray *array = [NSMutableArray new];
        [self.allMembers enumerateObjectsUsingBlock:^(QX9_GCChatGiftChooseModel_MY7 * obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if (obj.isSelect) [array addObject:obj.member];
        }];
        self.selectMembersHandle(array.copy);
    }
}

- (void)tapBg {
    [self.searchTextField resignFirstResponder];
}

#pragma mark - table view

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.dataSource.count) {
        return UITableViewCell.new;
    }
    QX9_GCChatGiftChooseCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:@"GCChatGiftChooseCell"];
    if (cell == nil) {
        cell = [[QX9_GCChatGiftChooseCell_MY7 alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"GCChatSettingFamilyApplyCell"];
    }
    [cell attachData:self.dataSource[indexPath.row]];

    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.row >= self.dataSource.count) {
        return;
    }
    QX9_GCChatGiftChooseModel_MY7 *model = self.dataSource[indexPath.row];
    model.select = !model.isSelect;
    
    [self checkSelectAll];
}

#pragma mark - lazy
- (UITextField *)searchTextField {
    if (!_searchTextField) {
        _searchTextField  = [[UITextField alloc] initWithFrame:CGRectMake(16, StatusBar_H +4, Screen_W - 62 - 16, 36)];
        _searchTextField.font = GCFont_Regular(14);
        _searchTextField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"输入家族成员昵称" attributes:@{NSFontAttributeName: GCFont_Regular(14), NSForegroundColorAttributeName: GCColor_Text4}];
        [_searchTextField roundCornerRadius:18.0 borderWidth:1 borderColor:[UIColor colorWithHexString:@"#DBDBDD"]];
        _searchTextField.delegate = self;
        [_searchTextField addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
        
        UIView *vBg = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 31, 20)];
        //iOS14需要一个背景，否则宽度不能设置
        UIImageView *imageV = [[UIImageView alloc] initWithImage:[GCModuleService imageNamed:@"icon_search_gray_18"]];
        imageV.contentMode = UIViewContentModeCenter;
        imageV.frame = CGRectMake(9, 0, 18, 18);
        [vBg addSubview:imageV];
        _searchTextField.leftViewMode = UITextFieldViewModeAlways;
        _searchTextField.leftView = vBg;
        _searchTextField.clearButtonMode = UITextFieldViewModeWhileEditing;
    }
    return _searchTextField;
}

- (UIButton *)doneBtn {
    if (!_doneBtn) {
        _doneBtn = [UIButton new];
        [_doneBtn setTitle:@"确认" forState:UIControlStateNormal];
        [_doneBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _doneBtn.titleLabel.font = GCFont_Regular(14);
        _doneBtn.backgroundColor = GCColor_Red;
        [_doneBtn roundCornerRadius:8 borderWidth:0 borderColor:nil];
        [_doneBtn addTarget:self action:@selector(done:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _doneBtn;
}

- (UIButton *)selectAllBtn {
    if (!_selectAllBtn) {
        _selectAllBtn = [UIButton new];
        [_selectAllBtn setTitle:@"所有女神" forState:UIControlStateNormal];
        [_selectAllBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        _selectAllBtn.titleLabel.font = GCFont_Regular(16);
        [_selectAllBtn setImage:[GCModuleService imageNamed:@"icon_unselect_gray_22"] forState:UIControlStateNormal];
        [_selectAllBtn setImage:[GCModuleService imageNamed:@"icon_select_red_22"] forState:UIControlStateSelected];
        _selectAllBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
        [_selectAllBtn setContentEdgeInsets:UIEdgeInsetsMake(0, 0, 0, 0)];
        [_selectAllBtn setImageEdgeInsets:UIEdgeInsetsMake(0, 0, 0, 0)];
        [_selectAllBtn setTitleEdgeInsets:UIEdgeInsetsMake(0, 6, 0, 0)];
        [_selectAllBtn addTarget:self action:@selector(selectAllAction:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _selectAllBtn;
}

- (UIButton *)maleBtn {
    if (!_maleBtn) {
        _maleBtn = [UIButton new];
        _maleBtn.titleLabel.font = GCFont_Regular(12);
        [_maleBtn setTitle:@"男神" forState:UIControlStateNormal];
        [_maleBtn setTitleColor:GCColor_Text4 forState:UIControlStateNormal];
        [_maleBtn setTitleColor:GCColor_Text1 forState:UIControlStateSelected];
        [_maleBtn setBackgroundImage:[UIImage imageWithColor:GCColorFromString(@"#F7F7F8")] forState:UIControlStateSelected];
        [_maleBtn setBackgroundImage:[UIImage imageWithColor:UIColor.whiteColor] forState:UIControlStateNormal];
        [_maleBtn roundCornerRadius:10 borderWidth:0 borderColor:nil];
        [_maleBtn addTarget:self action:@selector(maleAction:) forControlEvents:UIControlEventTouchUpInside];
        
    }
    return _maleBtn;
}

- (UIButton *)femaleBtn {
    if (!_femaleBtn) {
        _femaleBtn = [UIButton new];
        _femaleBtn.titleLabel.font = GCFont_Regular(12);
        [_femaleBtn setTitle:@"女神" forState:UIControlStateNormal];
        [_femaleBtn setTitleColor:GCColor_Text4 forState:UIControlStateNormal];
        [_femaleBtn setTitleColor:GCColor_Text1 forState:UIControlStateSelected];
        [_femaleBtn setBackgroundImage:[UIImage imageWithColor:GCColorFromString(@"#F7F7F8")] forState:UIControlStateSelected];
        [_femaleBtn setBackgroundImage:[UIImage imageWithColor:UIColor.whiteColor] forState:UIControlStateNormal];
        [_femaleBtn roundCornerRadius:10 borderWidth:0 borderColor:nil];
        [_femaleBtn addTarget:self action:@selector(femaleAction:) forControlEvents:UIControlEventTouchUpInside];
        _femaleBtn.selected = YES;
    }
    return _femaleBtn;
}

@end
