//
//  GCFamilySearchViewController.m
//  GCIM
//
//  Created by 与非 on 2022/1/12.
//

#import "QX9_GCFamilySearchViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>
#import <GCPublic/GCDataSource.h>

#import <GCPublic/GCFamilyDetailModel.h>
#import "QX9_GCChatRoomDetaillViewController_MY7.h"

@interface QX9_GCFamilySearchViewController_MY7 ()<UITextFieldDelegate>

/// 搜索框
@property (nonatomic, strong) UITextField * searchTf;

/// 搜索按钮
@property (nonatomic, strong) UIButton * searchBtn;

        

@end

@implementation QX9_GCFamilySearchViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self setupView];
    [self.searchTf becomeFirstResponder];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
#pragma mark- initUI
// ui布局初始化
- (void)setupView {
    [self initNavigationItemWithTitle:@"搜索" backgroundColor:nil showLine:NO];
    
    self.view.backgroundColor = GCColor_Background;
    
    [self.view addSubview:self.searchBtn];
    [self.searchBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.top.offset(NaviBar_H);
        make.height.mas_equalTo(36);
        make.width.mas_equalTo(50);
    }];
    self.searchBtn.layer.cornerRadius = 8;
    self.searchBtn.clipsToBounds = YES;
    
    UIView * tfBg = [UIView new];
    tfBg.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:tfBg];
    [tfBg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.top.offset(NaviBar_H);
        make.height.mas_equalTo(36);
        make.right.equalTo(self.searchBtn.mas_left).offset(-10);
    }];
    tfBg.layer.cornerRadius = 8;
    tfBg.clipsToBounds = YES;
    
    [tfBg addSubview:self.searchTf];
    [self.searchTf mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.mas_equalTo(UIEdgeInsetsMake(0, 16, 0, 16));
    }];
    
    
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self.view endEditing:YES];
}

#pragma mark - KVO
-(void)changedTextField:(UITextField *)textField
{
    if (textField.text.length) {
        self.searchBtn.enabled = YES;
    } else {
        self.searchBtn.enabled = NO;
    }
}
#pragma mark- Tf delegate
- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string{
    //敲删除键
    if ([string length]==0) {
        return YES;
    }
    //字数限制
//    int limitNum = 6;
//    if ([textField.text length]>=limitNum)
//        return NO;
    
    //获得当前输入框内的字符串
    NSMutableString *fieldText=[NSMutableString stringWithString:textField.text];
    
    NSCharacterSet *cs = [[NSCharacterSet characterSetWithCharactersInString:@"0123456789"] invertedSet];
    NSString *filtered = [[string componentsSeparatedByCharactersInSet:cs] componentsJoinedByString:@""];
    
    if (![string isEqualToString:filtered]) {
        return NO;
    }
    [fieldText replaceCharactersInRange:range withString:string];
//    NSString *finalText=[fieldText copy];
//    if ([finalText length]>=limitNum) {
//        textField.text=[finalText substringToIndex:limitNum];
//        return NO;
//    }
    return YES;
}


#pragma mark- Event

/// 搜索
- (void)searchAction {
    WeakSelf(self);
    
    [[[self.api makeDataClass:[GCFamilyDetailModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            GCFamilyDetailModel * model = response.data;
            if (model.info.familyId <= 0) {
                MWToast.showMsg(@"家族不存在");
                return;
            }
            //搜索到直接跳转到 详情
            QX9_GCChatRoomDetaillViewController_MY7 * vc = [[QX9_GCChatRoomDetaillViewController_MY7 alloc] initWithChatRoomId:model.info.familyId];
            [self.navigationController pushViewController:vc animated:YES];
        } else {
            MWToast.showMsg(response.msg);
        }
        
    }] searchFamilyWithAccount:self.searchTf.text];
}

#pragma mark- Getting


- (UITextField *)searchTf {
    if (!_searchTf) {
        _searchTf = [[UITextField alloc] init];
        _searchTf.delegate = self;
        _searchTf.textColor = GCColor_Text1;
        _searchTf.backgroundColor = [UIColor whiteColor];
        
        [_searchTf addTarget:self action:@selector(changedTextField:) forControlEvents:UIControlEventEditingChanged];
        _searchTf.placeholder = @"家族ID搜索";
        _searchTf.keyboardType = UIKeyboardTypeNumberPad;
        _searchTf.font = GCFont_Regular(14);
    }
    return _searchTf;
}
        
 
- (UIButton *)searchBtn {
    if (!_searchBtn) {
        _searchBtn = [UIButton new];
        [_searchBtn addTarget:self action:@selector(searchAction)  forControlEvents:UIControlEventTouchUpInside];
        [_searchBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_searchBtn setTitle:@"搜索" forState:UIControlStateNormal];
        [_searchBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
        [_searchBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red_Disable] forState:UIControlStateDisabled];
        _searchBtn.titleLabel.font = GCFont_Regular(14);
        _searchBtn.enabled = NO;
    }
    return _searchBtn;
}

@end
