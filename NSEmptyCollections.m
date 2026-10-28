/*
This file is part of Darling.

Copyright (C) 2026 Jose Alberto de la Cruz Malena

Darling is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

Darling is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/

// El arreglo y el diccionario vacíos de los literales @[] y @{}. Con mínimo
// macOS 11, clang no llama a +array ni a +dictionary: usa la dirección de
// __NSArray0__struct y __NSDictionary0__struct, que dyld busca en
// CoreFoundation. Cada uno es un objeto fijo, solo el isa, de una clase sin
// elementos. No están en el heap: retain y release no hacen nada.

#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSEnumerator.h>
#import <Foundation/NSException.h>
#include <limits.h>

@interface __NSArray0 : NSArray
@end

@interface __NSDictionary0 : NSDictionary
@end

extern char __NSArray0_clase __asm__("_OBJC_CLASS_$___NSArray0");
extern char __NSDictionary0_clase __asm__("_OBJC_CLASS_$___NSDictionary0");

struct { void *isa; } __NSArray0__struct = { &__NSArray0_clase };
struct { void *isa; } __NSDictionary0__struct = { &__NSDictionary0_clase };

#define NS_VACIO_SIN_CONTEO \
    - (id)retain { return self; } \
    - (oneway void)release { } \
    - (id)autorelease { return self; } \
    - (NSUInteger)retainCount { return UINT_MAX; } \
    - (void)dealloc { if (0) [super dealloc]; } \
    - (id)copyWithZone:(NSZone *)zone { return self; }

@implementation __NSArray0

NS_VACIO_SIN_CONTEO

- (NSUInteger)count
{
    return 0;
}

- (id)objectAtIndex:(NSUInteger)index
{
    [NSException raise:NSRangeException format:@"*** -[__NSArray0 objectAtIndex:]: index %lu beyond bounds for empty NSArray",
        (unsigned long)index];
    return nil;
}

@end

@implementation __NSDictionary0

NS_VACIO_SIN_CONTEO

- (NSUInteger)count
{
    return 0;
}

- (id)objectForKey:(id)key
{
    return nil;
}

- (NSEnumerator *)keyEnumerator
{
    return [(NSArray *)&__NSArray0__struct objectEnumerator];
}

@end
