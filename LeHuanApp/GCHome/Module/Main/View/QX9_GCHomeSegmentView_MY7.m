//
//  QX9_GCHomeSegmentView_MY7.m
//  GCHome
//
//  Created by Apple on 2024/3/11.
//

#import "QX9_GCHomeSegmentView_MY7.h"
#import "GCPublic.h"
/*
#import <AFPageClient/AFSegmentView.h>
#import <AFPageClient/AFSegmentConfiguration.h>
#import <AFPageClient/AFPageItem.h>
*/

@interface QX9_GCHomeSegmentView_MY7 ()/*<AFSegmentViewDelegate>*/


//@property (strong, nonatomic) AFSegmentView         *segmentView;

@property (nonatomic, strong)NSArray *items;
@property (nonatomic, strong)UIView *searchView;
@property (nonatomic, strong)NSMutableArray *btns;

@property (nonatomic, strong)UIView *sliderV;

@end

@implementation QX9_GCHomeSegmentView_MY7


- (instancetype)init
{
    self = [super init];
    if (self) {
        [self setupUI];
    }
    return self;
}


- (void)setupUI
{
    NSArray *titleArray = @[@"推荐",@"附近"];
    CGFloat btnWidth = 50;
    CGFloat offsetX = 16;
    
    for (NSInteger i = 0; i<titleArray.count; i++) {
        
        UIButton *aButton = UIButton.new;
        [aButton setTitle:titleArray[i] forState:UIControlStateNormal];
        [aButton setTitleColor:GCColor_Text1 forState:UIControlStateSelected];
        [aButton setTitleColor:GCColor_Text4 forState:UIControlStateNormal];
        [aButton addTarget:self action:@selector(segmentActions:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:aButton];
        [aButton mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(0);
            make.left.offset(offsetX+btnWidth*i);
            make.width.equalTo(@(btnWidth));
            make.bottom.offset(0);
        }];
        aButton.tag = 9999+ i;
        
        [self.btns addObject:aButton];
    }
    
    
    [self addSubview:self.searchView];
    [self.searchView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.right.offset(-10);
        make.width.equalTo(@(120));
        make.height.equalTo(@(30));
    }];
    GCViewRadius(_searchView, 15);
    
    [self addSubview:self.sliderV];
    
    CGFloat sliderCx = [self centerXOfSliderV:0];
    self.sliderV.frame = CGRectMake(sliderCx, 36, 14, 4);
    
    [self configBtnStatus:0];
    
    
}

- (CGFloat)centerXOfSliderV:(NSInteger)index
{
    CGFloat btnWidth = 50;
    CGFloat offsetX = 16;
    
    CGFloat centerOfX = (btnWidth - 14)/2.0f;
    
    CGFloat cx = (offsetX + centerOfX) +btnWidth*index;
    return cx;
}

- (UIView *)sliderV
{
    if (!_sliderV) {
        _sliderV = UIView.new;
        _sliderV.backgroundColor = Color(@"#FF4C66");
        GCViewRadius(_sliderV, 2);
    }
    return _sliderV;
}


- (void)configSliderV:(NSInteger)index{
    
   // UIButton *selectBtn = self.btns[index];
    
    [UIView animateWithDuration:0.3 animations:^{
        
        //CGFloat sliderCx = [self centerXOfSliderV:0];
        CGRect frame = self.sliderV.frame;
        frame.origin.x = [self centerXOfSliderV:index];
        self.sliderV.frame = frame;
    }];
    
}



/*
- (AFPageItem *)pageItem
{
    AFPageItem *item = AFPageItem.new;
    item.textColor = GCColor_Text4;
    item.selectedTextColor = GCColor_Text1;
    item.font = Fnt(16);
    item.selectedFont = Fnt(18);
    item.backgroundColor = [UIColor clearColor];
    return item;
}*/


- (UIView *)searchView
{
    if (!_searchView) {
        _searchView = UIView.new;
        _searchView.backgroundColor = [UIColor whiteColor];
        
        UIImageView *iconImgV = UIImageView.new;
        [_searchView addSubview:iconImgV];
        iconImgV.image = [UIImage imageNamed:@"icon_search_gray_18"];
        
        [iconImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.offset(0);
            make.left.offset(10);
            make.width.height.equalTo(@(15));
        }];
        
        UILabel *titleLb = UILabel.new;
        titleLb.text = @"搜索";
        titleLb.font = Fnt(14);
        titleLb.textColor = Color(@"#CFCFCF");
        [_searchView addSubview:titleLb];
        [titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.offset(0);
            make.left.equalTo(iconImgV.mas_right).offset(10);
        }];
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(searchAction)];
        [_searchView addGestureRecognizer:tap];
    }
    return _searchView;
}


- (NSMutableArray *)btns
{
    if (!_btns) {
        _btns = [[NSMutableArray alloc] init];
    }
    return _btns;
}

#pragma mark - actions

- (void)searchAction
{
    !_searchHandler ?: _searchHandler();
}

- (void)segmentActions:(UIButton *)btn
{
    NSInteger index = btn.tag - 9999;
    [self configBtnStatus:index];
    [self configSliderV:index];
    !_itemClickBlk ?: _itemClickBlk(index);
}

- (void)configBtnStatus:(NSInteger)index
{
    for (UIButton *btn in self.btns) {
        btn.selected = NO;
        btn.titleLabel.font = Fnt(16);
    }
    
    UIButton *selectBtn = self.btns[index];
    selectBtn.selected = YES;
    selectBtn.titleLabel.font = Fnt(18);
    
}


- (void)reloadSegmentView:(NSInteger)index
{
   // [self.segmentView selectedAtIndex:index];
    //[self.segmentView reloadData];
   // [self.segmentView update];
    [self configBtnStatus:index];
    [self configSliderV:index];
    
   // [self.segmentView selectedAtIndex:index];
    
   //UIScrollView *aScrollView =  [self.viewController performSelector:@selector(superScrollView)];
   // self.segmentView.configuration.scrollBarAnimated = YES;
    //[self.segmentView didScrollHorizontal:aScrollView];
    
    
}
@end
