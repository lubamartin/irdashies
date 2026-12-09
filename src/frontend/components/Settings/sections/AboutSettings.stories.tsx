import type { Meta, StoryObj } from '@storybook/react-vite';
import { DashboardProvider } from '@irdashies/context';
import { mockDashboardBridge } from '@irdashies/storybook';
import type { DashboardBridge } from '@irdashies/types';
import { AboutSettings } from './AboutSettings';

const bridgeWithRaceos: DashboardBridge = {
  ...mockDashboardBridge,
  getRaceosOptIn: () => Promise.resolve(false),
  setRaceosOptIn: () => Promise.resolve(),
};

const meta = {
  title: 'components/Settings/AboutSettings',
  component: AboutSettings,
  parameters: { layout: 'fullscreen' },
} satisfies Meta<typeof AboutSettings>;

export default meta;
type Story = StoryObj<typeof meta>;

export const WithRaceosToggle: Story = {
  decorators: [
    (Story) => (
      <DashboardProvider bridge={bridgeWithRaceos}>
        <div className="settings-shell max-w-3xl p-6 text-white">
          <Story />
        </div>
      </DashboardProvider>
    ),
  ],
};
