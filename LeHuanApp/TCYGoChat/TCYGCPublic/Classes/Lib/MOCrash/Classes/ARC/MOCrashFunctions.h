//
//  MOCrashFunctions.h
//  MOCrash
//
//  Created by MOiMac on 2021/7/27.
//

#import <objc/runtime.h>

#ifndef MOCrashFunctions_h
#define MOCrashFunctions_h

#define MOCrash_SuppressPerformSelectorLeakWarning(Stuff)\
do { \
_Pragma("clang diagnostic push") \
_Pragma("clang diagnostic ignored \"-Warc-performSelector-leaks\"") \
Stuff; \
_Pragma("clang diagnostic pop") \
} while (0)


@class MOCrashError;

typedef void(^MOCrashErrorHandler)(MOCrashError * error);

typedef struct MOIMPNode *MOPtrToIMP;
typedef MOPtrToIMP IMPlist;
struct MOIMPNode{
    IMP imp;
    MOPtrToIMP next;
};

/** 向IMP链表中追加IMP*/
static inline void MOCrash_InsertIMPToList(IMPlist list,IMP imp){
    MOPtrToIMP nextNode = malloc(sizeof(struct MOIMPNode));
    nextNode->imp = imp;
    nextNode->next = list->next;
    list->next = nextNode;
}

/** 判断IMP链表中有没有此元素。
 注意：libobjc中的c函数无效，这时候需要通过手动建立映射关系来替代
 */
static inline BOOL MOCrash_ImpExistInList(IMPlist list, IMP imp){
    if (list->imp == imp) {
        return YES;
    }else{
        if (list->next != NULL) {
            return MOCrash_ImpExistInList(list->next,imp);
        }else{
            return NO;
        }
    }
}

struct MOCrashErrorBody{
    const char *function_name;
    const char *function_class;
};

typedef struct MOCrashErrorBody MOErrorInfos;

//MARK:创建错误信息
/** 创建错误信息*/
static inline MOErrorInfos MOCrashErrorInfosMake(const char *function_class,const char *function_name)
{
    MOErrorInfos errorInfos;
    errorInfos.function_name = function_name;
    errorInfos.function_class = function_class;
    return errorInfos;
}

//MARK:交换实例方法
/** 交换实例方法*/
static inline void MOCrash_EXChangeInstanceMethod(Class _originalClass ,SEL _originalSel,Class _targetClass ,SEL _targetSel){
    Method methodOriginal = class_getInstanceMethod(_originalClass, _originalSel);
    Method methodNew = class_getInstanceMethod(_targetClass, _targetSel);
    BOOL didAddMethod = class_addMethod(_originalClass, _originalSel, method_getImplementation(methodNew), method_getTypeEncoding(methodNew));
    if (didAddMethod) {
        class_replaceMethod(_originalClass, _targetSel, method_getImplementation(methodOriginal), method_getTypeEncoding(methodOriginal));
    }else{
        method_exchangeImplementations(methodOriginal, methodNew);
    }
}

//MARK:交换类方法
/** 交换类方法*/
static inline void MOCrash_EXChangeClassMethod(Class _class ,SEL _originalSel,SEL _exchangeSel){
    Method methodOriginal = class_getClassMethod(_class, _originalSel);
    Method methodNew = class_getClassMethod(_class, _exchangeSel);
    method_exchangeImplementations(methodOriginal, methodNew);
}



#endif /* MOCrashFunctions_h */
