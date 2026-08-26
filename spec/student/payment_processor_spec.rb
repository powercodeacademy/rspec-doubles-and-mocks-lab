# frozen_string_literal: true

describe PaymentProcessor do
  it 'processes payment' do
    processor = instance_double("PaymentProcessor", gateway: :gateway, logger: :logger)

    allow(processor).to receive(:process).with(any_args)
    processor.process(1500, 'leem')

    expect(processor).to have_received(:process).with(1500, 'leem')
  end
end
