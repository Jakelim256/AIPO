---
title: Shared UI Components (@lambda256/clair-ui)
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/frontend"
---
# Shared UI Components (@lambda256/clair-ui)

## TL;DR

모든 앱에서 사용하는 통합 UI 컴포넌트 라이브러리입니다.
- **Package**: `@lambda256/clair-ui`
- **Tech**: React, Radix UI, Tailwind CSS
- **Storybook**: http://localhost:6006 (dev)
- **컴포넌트**: 50+ 재사용 가능한 UI 컴포넌트
- **테마**: 일관된 디자인 시스템

⏱️ Reading time: ~12 minutes

## Overview

clair-ui는 Lambda Clair 프론트엔드의 통합 디자인 시스템을 구현한 컴포넌트 라이브러리입니다.

## Architecture

```
packages/ui/
├── src/
│   ├── components/              # UI 컴포넌트
│   │   ├── button/
│   │   ├── input/
│   │   ├── select/
│   │   ├── table/
│   │   ├── dialog/
│   │   └── ...
│   ├── hooks/                   # Custom React hooks
│   ├── lib/                     # 유틸리티
│   └── styles/                  # 전역 스타일
├── .storybook/                  # Storybook 설정
└── stories/                     # 컴포넌트 스토리
```

## Technology Stack

### Radix UI

**Purpose**: 접근성 우선 headless UI primitives

**사용 컴포넌트:**
- Dialog (Modal)
- Dropdown Menu
- Select
- Tabs
- Toast
- Tooltip

**장점:**
- WAI-ARIA 표준 준수
- 키보드 네비게이션
- Focus 관리
- Screen reader 지원

### Tailwind CSS

**Purpose**: 유틸리티 기반 스타일링

**설정:**
```typescript
// tailwind.config.ts
export default {
  content: [
    './src/**/*.{ts,tsx}',
    '../../apps/*/app/**/*.{ts,tsx}',  // 모든 앱
    '../../apps/*/components/**/*.{ts,tsx}'
  ],
  theme: {
    extend: {
      colors: {
        primary: {
          50: '#f0f9ff',
          100: '#e0f2fe',
          // ...
          900: '#0c4a6e'
        },
        secondary: {...},
        accent: {...}
      },
      fontFamily: {
        sans: ['Inter', 'sans-serif']
      }
    }
  }
}
```

## Core Components

### 1. Button

**Variants:**
- `primary` - 주요 액션
- `secondary` - 보조 액션
- `outline` - 아웃라인
- `ghost` - 텍스트만
- `destructive` - 삭제 등 위험한 액션

**Sizes:**
- `sm` - 24px height
- `md` - 32px height (default)
- `lg` - 40px height

**Usage:**
```typescript
import { Button } from '@lambda256/clair-ui';

<Button variant="primary" size="md" onClick={handleClick}>
  Search
</Button>

<Button variant="destructive" disabled={isLoading}>
  Delete
</Button>
```

**Props:**
```typescript
interface ButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: 'primary' | 'secondary' | 'outline' | 'ghost' | 'destructive';
  size?: 'sm' | 'md' | 'lg';
  loading?: boolean;
  icon?: React.ReactNode;
}
```

### 2. Input

**Types:**
- Text
- Email
- Password
- Number
- Search

**Features:**
- Label 지원
- Error message
- Helper text
- Icon (prefix/suffix)

**Usage:**
```typescript
import { Input } from '@lambda256/clair-ui';

<Input
  label="Email"
  type="email"
  placeholder="name@example.com"
  error="Invalid email"
  helperText="We'll never share your email"
/>

<Input
  type="search"
  placeholder="Search..."
  icon={<SearchIcon />}
/>
```

### 3. Select

**Features:**
- Single/Multi select
- Search/Filter
- Custom options
- Grouped options

**Usage:**
```typescript
import { Select } from '@lambda256/clair-ui';

<Select
  label="Network"
  options={[
    { value: 'ethereum', label: 'Ethereum' },
    { value: 'bitcoin', label: 'Bitcoin' },
    { value: 'tron', label: 'Tron' }
  ]}
  value={network}
  onChange={setNetwork}
/>

<Select
  label="Tags"
  options={tagOptions}
  multiple
  searchable
  value={selectedTags}
  onChange={setSelectedTags}
/>
```

### 4. Table

**Features:**
- Sorting
- Pagination
- Row selection
- Custom cell rendering
- Sticky header

**Usage:**
```typescript
import { Table } from '@lambda256/clair-ui';

<Table
  columns={[
    { key: 'hash', header: 'Transaction Hash', sortable: true },
    { key: 'from', header: 'From' },
    { key: 'to', header: 'To' },
    {
      key: 'value',
      header: 'Value',
      render: (row) => `${row.value} ETH`
    }
  ]}
  data={transactions}
  onSort={(key, order) => handleSort(key, order)}
  onRowClick={(row) => router.push(`/tx/${row.hash}`)}
  selectable
  onSelectionChange={setSelected}
/>
```

**Props:**
```typescript
interface TableProps<T> {
  columns: Column<T>[];
  data: T[];
  sortable?: boolean;
  onSort?: (key: string, order: 'asc' | 'desc') => void;
  selectable?: boolean;
  onSelectionChange?: (selected: T[]) => void;
  onRowClick?: (row: T) => void;
  loading?: boolean;
  emptyMessage?: string;
}
```

### 5. Dialog (Modal)

**Features:**
- Centered/Full-screen
- Backdrop dismiss
- Escape key close
- Focus trap

**Usage:**
```typescript
import { Dialog } from '@lambda256/clair-ui';

const [open, setOpen] = useState(false);

<Dialog
  open={open}
  onOpenChange={setOpen}
  title="Create Project"
  description="Enter project details"
>
  <ProjectForm onSubmit={handleSubmit} />
  <Dialog.Footer>
    <Button variant="outline" onClick={() => setOpen(false)}>
      Cancel
    </Button>
    <Button variant="primary" onClick={handleCreate}>
      Create
    </Button>
  </Dialog.Footer>
</Dialog>
```

### 6. Tabs

**Features:**
- Horizontal/Vertical
- Keyboard navigation
- Custom tab content

**Usage:**
```typescript
import { Tabs } from '@lambda256/clair-ui';

<Tabs defaultValue="all">
  <Tabs.List>
    <Tabs.Trigger value="all">All</Tabs.Trigger>
    <Tabs.Trigger value="pending">Pending</Tabs.Trigger>
    <Tabs.Trigger value="completed">Completed</Tabs.Trigger>
  </Tabs.List>
  <Tabs.Content value="all">
    <TransactionList status="all" />
  </Tabs.Content>
  <Tabs.Content value="pending">
    <TransactionList status="pending" />
  </Tabs.Content>
</Tabs>
```

### 7. Toast

**Usage:**
```typescript
import { useToast } from '@lambda256/clair-ui';

function MyComponent() {
  const { toast } = useToast();

  const handleSuccess = () => {
    toast({
      title: 'Success',
      description: 'Project created successfully',
      variant: 'success'
    });
  };

  const handleError = () => {
    toast({
      title: 'Error',
      description: 'Failed to create project',
      variant: 'destructive'
    });
  };

  return <Button onClick={handleSuccess}>Create</Button>;
}
```

### 8. Chart Components

**Based on**: Chart.js

**Types:**
- Line Chart
- Bar Chart
- Pie Chart
- Donut Chart

**Usage:**
```typescript
import { LineChart } from '@lambda256/clair-ui';

<LineChart
  data={{
    labels: ['Jan', 'Feb', 'Mar', 'Apr'],
    datasets: [
      {
        label: 'Transactions',
        data: [100, 200, 150, 300],
        borderColor: 'rgb(75, 192, 192)'
      }
    ]
  }}
  options={{
    responsive: true,
    maintainAspectRatio: false
  }}
/>
```

## Custom Hooks

### useDebounce

```typescript
import { useDebounce } from '@lambda256/clair-ui';

function SearchInput() {
  const [value, setValue] = useState('');
  const debouncedValue = useDebounce(value, 500);

  useEffect(() => {
    // API call with debounced value
    searchAPI(debouncedValue);
  }, [debouncedValue]);

  return <Input value={value} onChange={(e) => setValue(e.target.value)} />;
}
```

### useMediaQuery

```typescript
import { useMediaQuery } from '@lambda256/clair-ui';

function ResponsiveComponent() {
  const isMobile = useMediaQuery('(max-width: 768px)');

  return isMobile ? <MobileView /> : <DesktopView />;
}
```

### useLocalStorage

```typescript
import { useLocalStorage } from '@lambda256/clair-ui';

function ThemeToggle() {
  const [theme, setTheme] = useLocalStorage('theme', 'light');

  return (
    <Button onClick={() => setTheme(theme === 'light' ? 'dark' : 'light')}>
      Toggle Theme
    </Button>
  );
}
```

## Storybook

### Running Storybook

```bash
cd ~/clair/lambda-clair-fe

# Storybook 개발 서버
pnpm --filter @lambda256/clair-ui storybook

# Port: http://localhost:6006
```

### Writing Stories

```typescript
// src/components/button/Button.stories.tsx
import type { Meta, StoryObj } from '@storybook/react';
import { Button } from './Button';

const meta = {
  title: 'Components/Button',
  component: Button,
  tags: ['autodocs'],
  argTypes: {
    variant: {
      control: 'select',
      options: ['primary', 'secondary', 'outline', 'ghost', 'destructive']
    }
  }
} satisfies Meta<typeof Button>;

export default meta;
type Story = StoryObj<typeof meta>;

export const Primary: Story = {
  args: {
    variant: 'primary',
    children: 'Button'
  }
};

export const Loading: Story = {
  args: {
    variant: 'primary',
    loading: true,
    children: 'Loading...'
  }
};
```

## Theming

### CSS Variables

```css
/* src/styles/globals.css */
:root {
  --color-primary: 59 130 246;
  --color-secondary: 107 114 128;
  --color-accent: 251 146 60;

  --radius: 0.5rem;
  --font-sans: 'Inter', sans-serif;
}

.dark {
  --color-primary: 96 165 250;
  /* ... */
}
```

### Dark Mode

```typescript
import { ThemeProvider, useTheme } from '@lambda256/clair-ui';

// App root
function App() {
  return (
    <ThemeProvider defaultTheme="light" storageKey="clair-theme">
      <AppContent />
    </ThemeProvider>
  );
}

// Component
function ThemeToggle() {
  const { theme, setTheme } = useTheme();

  return (
    <Button onClick={() => setTheme(theme === 'light' ? 'dark' : 'light')}>
      {theme === 'light' ? '🌙' : '☀️'}
    </Button>
  );
}
```

## Testing

### Component Tests

```typescript
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { Button } from './Button';

describe('Button', () => {
  it('renders children', () => {
    render(<Button>Click me</Button>);
    expect(screen.getByRole('button', { name: 'Click me' })).toBeInTheDocument();
  });

  it('handles click', async () => {
    const handleClick = vi.fn();
    render(<Button onClick={handleClick}>Click</Button>);

    await userEvent.click(screen.getByRole('button'));
    expect(handleClick).toHaveBeenCalledOnce();
  });

  it('disables when loading', () => {
    render(<Button loading>Loading</Button>);
    expect(screen.getByRole('button')).toBeDisabled();
  });
});
```

## Best Practices

### Do ✅
- Storybook으로 컴포넌트 문서화
- Radix UI primitives 사용 (접근성)
- Tailwind 유틸리티 클래스 활용
- TypeScript props 타입 정의
- 단위 테스트 작성

### Don't ❌
- 직접 DOM 조작
- inline styles (Tailwind 사용)
- 접근성 무시
- Radix UI 없이 복잡한 컴포넌트 구현
- 중복 컴포넌트 생성

## Development Workflow

### Adding New Component

```bash
# 1. 컴포넌트 생성
mkdir packages/ui/src/components/my-component
touch packages/ui/src/components/my-component/MyComponent.tsx
touch packages/ui/src/components/my-component/MyComponent.stories.tsx
touch packages/ui/src/components/my-component/MyComponent.test.tsx

# 2. 구현
# ...

# 3. Storybook 확인
pnpm --filter @lambda256/clair-ui storybook

# 4. 테스트
pnpm --filter @lambda256/clair-ui test

# 5. Export
# packages/ui/src/index.ts
export { MyComponent } from './components/my-component/MyComponent';
```

### Using in Apps

```typescript
// apps/web/components/MyFeature.tsx
import { MyComponent } from '@lambda256/clair-ui';

function MyFeature() {
  return <MyComponent prop="value" />;
}
```

## Component Catalog

### Form Components
- Button
- Input
- Select
- Checkbox
- Radio
- Switch
- Textarea
- DatePicker
- FileUpload

### Data Display
- Table
- List
- Card
- Badge
- Tag
- Avatar
- Tooltip

### Feedback
- Toast
- Dialog (Modal)
- Alert
- Progress
- Skeleton
- Spinner

### Navigation
- Tabs
- Breadcrumb
- Pagination
- Menu
- Dropdown

### Layout
- Container
- Grid
- Stack
- Divider

### Charts
- LineChart
- BarChart
- PieChart
- DonutChart

## Related Documentation

### Frontend Apps
- 📖 [Web App](../web/web.md) - clair-ui 사용 예시
- 📖 [Customer Admin](../customer-admin/customer-admin.md) - Form 패턴

### Development
- 📖 [Frontend Overview](../frontend.md) - 전체 시스템
- 📖 [Storybook Docs](https://storybook.js.org/) - Storybook 공식 문서
- 📖 [Radix UI](https://www.radix-ui.com/) - Radix UI 문서

## Troubleshooting

### Tailwind 스타일 적용 안됨
```typescript
// tailwind.config.ts - content 경로 확인
content: [
  './src/**/*.{ts,tsx}',
  '../../apps/*/app/**/*.{ts,tsx}',  // 앱 경로 포함 필수
]
```

### Storybook 빌드 오류
```bash
# 캐시 초기화
rm -rf .storybook-cache node_modules/.cache
pnpm install
pnpm storybook
```

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2025-01-30 | Initial UI components guide |
